import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:uuid/uuid.dart';
import 'package:project_cumacariikan/core/utils/image_helper.dart';
import 'package:project_cumacariikan/models/scan_model.dart';
import 'package:project_cumacariikan/services/gemini_service.dart';
import 'package:project_cumacariikan/services/firestore_service.dart';
import 'package:project_cumacariikan/services/storage_service.dart';
import 'package:project_cumacariikan/services/image_service.dart';

class ScanProvider with ChangeNotifier {
  final GeminiService _geminiService = GeminiService();
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();
  final Uuid _uuid = const Uuid();

  ScanModel? _currentScan;
  Uint8List? _lastScanImageBytes;
  bool _isAnalyzing = false;
  String? _errorMessage;
  String? _syncWarning;
  String? _currentUid;

  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<List<ScanModel>>? _scansSubscription;

  // Riwayat pemindaian (sinkron dengan Cloud Firestore)
  final List<ScanModel> _scanHistory = [];

  // Favorit (sinkron dengan Cloud Firestore)
  final Set<String> _favoriteIds = {};

  // Cache image bytes per scan ID untuk tampilan cepat
  final Map<String, Uint8List> _scanImageBytesCache = {};

  ScanModel? get currentScan => _currentScan;
  Uint8List? get lastScanImageBytes => _lastScanImageBytes;
  bool get isAnalyzing => _isAnalyzing;
  String? get errorMessage => _errorMessage;
  String? get syncWarning => _syncWarning;

  List<ScanModel> get scanHistory => List.unmodifiable(_scanHistory);

  List<ScanModel> get favorites =>
      _scanHistory.where((s) => _favoriteIds.contains(s.id) && s.isFishIdentified).toList();

  bool isFavorite(String scanId) => _favoriteIds.contains(scanId);

  // # bagian listener sinkronisasi riwayat dan favorit per akun dari Firestore
  ScanProvider() {
    _initAuthListener();
  }

  void _initAuthListener() {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        _currentUid = currentUser.uid;
        loadUserScans(currentUser.uid);
      }

      _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          if (_currentUid != user.uid || _scansSubscription == null) {
            _currentUid = user.uid;
            loadUserScans(user.uid);
          }
        } else {
          _currentUid = null;
          _scansSubscription?.cancel();
          _scansSubscription = null;
          _scanHistory.clear();
          _favoriteIds.clear();
          _scanImageBytesCache.clear();
          _currentScan = null;
          _lastScanImageBytes = null;
          _syncWarning = null;
          notifyListeners();
        }
      });
    } catch (e) {
      debugPrint('ScanProvider auth listener note: $e');
    }
  }

  void _applyLoadedScans(List<ScanModel> scans) {
    _scanHistory.clear();
    _scanHistory.addAll(scans);
    _favoriteIds.clear();
    for (final s in scans) {
      if (s.isFavorite) {
        _favoriteIds.add(s.id);
      }
      // Isi cache memori jika imageUrl berbentuk data URI base64
      if (!_scanImageBytesCache.containsKey(s.id) && s.imageUrl.startsWith('data:image')) {
        final decoded = ImageHelper.decodeDataUri(s.imageUrl);
        if (decoded != null) {
          _scanImageBytesCache[s.id] = decoded;
        }
      }
    }
    _syncWarning = null;
    notifyListeners();
  }

  /// Memuat dan mendengarkan data scan pengguna dari Cloud Firestore
  Future<void> loadUserScans(String uid) async {
    _currentUid = uid;

    // 1. Ambil data scan awal secara langsung
    try {
      final initialScans = await _firestoreService.getScans(uid);
      _applyLoadedScans(initialScans);
    } catch (e) {
      debugPrint('Error loading initial scans: $e');
      if (e.toString().toLowerCase().contains('permission')) {
        _syncWarning = 'Izin baca Cloud Firestore ditolak. Pastikan Firestore Rules sudah dipublikasikan di Firebase Console.';
        notifyListeners();
      }
    }

    // 2. Dengarkan stream real-time dari Firestore
    await _scansSubscription?.cancel();
    try {
      _scansSubscription = _firestoreService.getScansStream(uid).listen(
        (scans) {
          _applyLoadedScans(scans);
        },
        onError: (err) {
          debugPrint('Error in scans stream: $err');
          if (err.toString().toLowerCase().contains('permission')) {
            _syncWarning = 'Izin baca Cloud Firestore ditolak. Pastikan Firestore Rules sudah dipublikasikan di Firebase Console.';
            notifyListeners();
          }
        },
      );
    } catch (e) {
      debugPrint('Error subscribing to scans stream: $e');
    }
  }

  // # bagian toggle favorit dan sinkronisasi status ke Firestore
  /// Toggle favorit dengan penyimpanan lokal & sinkronisasi ke Firestore
  Future<void> toggleFavorite(String scanId, {String? uid}) async {
    final effectiveUid = uid ?? _currentUid ?? FirebaseAuth.instance.currentUser?.uid;
    final nowFav = !_favoriteIds.contains(scanId);

    if (nowFav) {
      _favoriteIds.add(scanId);
    } else {
      _favoriteIds.remove(scanId);
    }

    // Perbarui item di memori lokal secara instan
    ScanModel? targetScan;
    final index = _scanHistory.indexWhere((s) => s.id == scanId);
    if (index != -1) {
      _scanHistory[index] = _scanHistory[index].copyWith(isFavorite: nowFav);
      targetScan = _scanHistory[index];
    }
    if (_currentScan != null && _currentScan!.id == scanId) {
      _currentScan = _currentScan!.copyWith(isFavorite: nowFav);
      targetScan ??= _currentScan;
    }
    notifyListeners();

    // Simpan status favorit + dokumen lengkap ke Cloud Firestore
    if (effectiveUid != null && effectiveUid.isNotEmpty && effectiveUid != 'guest_user') {
      try {
        await _firestoreService.updateScanFavorite(
          uid: effectiveUid,
          scanId: scanId,
          isFavorite: nowFav,
          scan: targetScan,
        );
      } catch (e) {
        debugPrint('Error saving favorite to Firestore: $e');
        if (e.toString().toLowerCase().contains('permission')) {
          _syncWarning = 'Gagal menyimpan ke Cloud Firestore (izin ditolak).';
          notifyListeners();
        }
      }
    }
  }

  /// Cari scan berdasarkan ID dari riwayat atau currentScan
  ScanModel? getScanById(String scanId) {
    if (_currentScan != null && _currentScan!.id == scanId) {
      return _currentScan;
    }
    try {
      return _scanHistory.firstWhere((s) => s.id == scanId);
    } catch (_) {
      return null;
    }
  }

  /// Ambil image bytes cache untuk scan tertentu
  Uint8List? getImageBytesForScan(String scanId) {
    return _scanImageBytesCache[scanId];
  }

  // # bagian alur utama pemindaian gambar ke Gemini AI dan penyimpanan Firestore
  // Process & Identify Fish Image (Cross-platform)
  Future<ScanModel?> identifyImage({
    required Uint8List rawBytes,
    required String imagePath,
    required String uid,
  }) async {
    // Reset state sebelumnya
    _currentScan = null;
    _lastScanImageBytes = null;
    _errorMessage = null;

    _isAnalyzing = true;
    _lastScanImageBytes = rawBytes;
    notifyListeners();

    try {
      // 1. Compress Image Bytes untuk AI
      final compressedBytes = await ImageService.compressAndResizeBytes(rawBytes);
      final scanId = _uuid.v4();

      // 2. Analyze with Gemini (cepat dengan auto-fallback)
      final aiResult = await _geminiService.analyzeImage(
        imageBytes: compressedBytes,
        scanId: scanId,
        imageUrl: imagePath,
      );

      // 3. Siapkan URL gambar permanen (Storage URL atau Base64 thumbnail agar bertahan lintas login)
      String persistentImageUrl = '';
      if (uid.isNotEmpty && uid != 'guest_user') {
        persistentImageUrl = await _storageService.uploadScanImageBytes(
          uid: uid,
          scanId: scanId,
          bytes: compressedBytes,
        );
      }
      if (persistentImageUrl.isEmpty || persistentImageUrl.startsWith('blob:')) {
        persistentImageUrl = await ImageService.compressToDataUri(
          compressedBytes,
          maxDimension: 420,
          quality: 65,
        );
      }

      final scanResult = aiResult.copyWith(
        imageUrl: persistentImageUrl.isNotEmpty ? persistentImageUrl : imagePath,
      );

      // 4. Simpan ke Cloud Firestore agar permanen saat login kembali
      if (uid.isNotEmpty && uid != 'guest_user') {
        try {
          await _firestoreService
              .addScan(uid: uid, scan: scanResult)
              .timeout(const Duration(seconds: 10));
          _syncWarning = null;
        } catch (firestoreError) {
          debugPrint('Firestore add scan warning: $firestoreError');
          if (firestoreError.toString().toLowerCase().contains('permission')) {
            _syncWarning = 'Gagal menyimpan riwayat ke Firestore (izin ditolak).';
          }
        }
      }

      _currentScan = scanResult;
      final exists = _scanHistory.any((s) => s.id == scanResult.id);
      if (!exists) {
        _scanHistory.insert(0, scanResult);
      }
      _scanImageBytesCache[scanResult.id] = rawBytes;
      return scanResult;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  void clearCurrentScan() {
    _currentScan = null;
    _lastScanImageBytes = null;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _scansSubscription?.cancel();
    super.dispose();
  }
}
