import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:project_cumacariikan/models/user_model.dart';
import 'package:project_cumacariikan/services/auth_service.dart';
import 'package:project_cumacariikan/services/firestore_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? _userModel;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _authService.currentUser != null;
  User? get currentFirebaseUser => _authService.currentUser;

  // # bagian inisialisasi listener status autentikasi
  AuthProvider() {
    _init();
  }

  void _init() {
    final existing = _authService.currentUser;
    if (existing != null) {
      fetchUserProfile(existing.uid);
    }

    _authService.authStateChanges.listen((User? user) async {
      if (user != null) {
        await fetchUserProfile(user.uid);
      } else {
        _userModel = null;
        notifyListeners();
      }
    });
  }

  // # bagian pengambilan dan pemulihan profil pengguna dari Firestore
  Future<void> fetchUserProfile(String uid) async {
    try {
      var profile = await _firestoreService.getUserProfile(uid);

      // Jika akun sudah terdaftar di Auth tapi dokumen Firestore belum ada, buat otomatis
      if (profile == null) {
        final fbUser = _authService.currentUser;
        if (fbUser != null && fbUser.uid == uid) {
          final fallbackUser = UserModel(
            uid: uid,
            name: (fbUser.displayName != null && fbUser.displayName!.isNotEmpty)
                ? fbUser.displayName!
                : (fbUser.email?.split('@').first ?? 'Pengguna'),
            email: fbUser.email ?? '',
            photoUrl: fbUser.photoURL,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          try {
            await _firestoreService.createUserProfile(fallbackUser);
          } catch (e) {
            debugPrint('Auto-create missing Firestore user profile note: $e');
          }
          profile = fallbackUser;
        }
      }

      if (profile != null) {
        _userModel = profile;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
    }
  }

  /// Memperbarui cache profil lokal secara instan setelah Edit Profil
  void updateLocalUserProfile({String? name, String? photoUrl}) {
    final current = _userModel;
    final fbUser = _authService.currentUser;
    if (current != null) {
      _userModel = current.copyWith(
        name: name ?? current.name,
        photoUrl: photoUrl ?? current.photoUrl,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    } else if (fbUser != null) {
      _userModel = UserModel(
        uid: fbUser.uid,
        name: name ?? fbUser.displayName ?? 'Pengguna',
        email: fbUser.email ?? '',
        photoUrl: photoUrl ?? fbUser.photoURL,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  // # bagian proses login, registrasi, reset password, dan logout
  // Sign In
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        await fetchUserProfile(credential.user!.uid);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        name: name,
      );

      if (credential.user != null) {
        final newUser = UserModel(
          uid: credential.user!.uid,
          name: name,
          email: email,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        try {
          await _firestoreService.createUserProfile(newUser);
        } catch (firestoreError) {
          debugPrint('Firestore profile save note: $firestoreError');
        }
        _userModel = newUser;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Send Password Reset
  Future<bool> sendPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.sendPasswordResetEmail(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _authService.signOut();
    _userModel = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
