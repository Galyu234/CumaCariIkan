import 'package:flutter/foundation.dart';
import 'package:project_cumacariikan/models/user_model.dart';
import 'package:project_cumacariikan/services/firestore_service.dart';
import 'package:project_cumacariikan/services/storage_service.dart';

class ProfileProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  UserModel? _profile;
  Map<String, dynamic> _stats = {
    'totalScans': 0,
    'totalIdentified': 0,
    'uniqueSpecies': 0,
  };
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get profile => _profile;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // # bagian pengambilan data profil dan statistik dari Firestore
  Future<void> loadProfileAndStats(String uid) async {
    _isLoading = true;
    notifyListeners();

    try {
      _profile = await _firestoreService.getUserProfile(uid);
      _stats = await _firestoreService.getUserStats(uid);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // # bagian pembaruan nama dan foto profil pengguna
  Future<String?> updateProfile({
    required String uid,
    required String name,
    String? email,
    Uint8List? newPhotoBytes,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? photoUrl;
      if (newPhotoBytes != null) {
        photoUrl = await _storageService.uploadProfileImageBytes(
          uid: uid,
          bytes: newPhotoBytes,
        );
      }

      await _firestoreService.updateUserProfile(
        uid: uid,
        name: name,
        email: email,
        photoUrl: photoUrl,
      );

      _profile = _profile?.copyWith(
        name: name,
        photoUrl: photoUrl ?? _profile?.photoUrl,
        updatedAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
      return photoUrl ?? _profile?.photoUrl ?? '';
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }
}
