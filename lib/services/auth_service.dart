import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;

  // # bagian inisialisasi dan stream status autentikasi
  // Stream user auth changes
  Stream<User?> get authStateChanges {
    try {
      return _auth.authStateChanges();
    } catch (_) {
      return const Stream.empty();
    }
  }

  // Current user
  User? get currentUser {
    try {
      return _auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  // # bagian proses login dan registrasi Firebase Auth
  // Login with Email & Password
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw handleGeneralException(e);
    }
  }

  // Register with Email & Password
  Future<UserCredential> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final userCred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Update display name
      if (userCred.user != null) {
        try {
          await userCred.user!.updateDisplayName(name.trim());
        } catch (_) {}
      }

      return userCred;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw handleGeneralException(e);
    }
  }

  // # bagian reset password dan logout
  // Reset Password
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Gagal mengirim email reset password: $e';
    }
  }

  // Logout
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint('Error signing out: $e');
      throw 'Gagal keluar: $e';
    }
  }

  // # bagian pemetaan pesan error autentikasi
  // Friendly error messages in Bahasa Indonesia
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Akun dengan email ini tidak ditemukan.';
      case 'wrong-password':
        return 'Password yang Anda masukkan salah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun pengguna ini telah dinonaktifkan.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      case 'invalid-credential':
        return 'Email atau password salah. Silakan periksa kembali.';
      case 'network-request-failed':
        return 'Gagal terhubung ke jaringan. Periksa koneksi internet Anda.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Silakan coba lagi nanti.';
      case 'operation-not-allowed':
        return 'Metode Email/Password belum diaktifkan di Firebase Console. Silakan buka Firebase Console > Authentication > Sign-in method > Aktifkan Email/Password.';
      case 'api-key-not-valid':
        return 'API Key Firebase tidak valid. Periksa konfigurasi firebase_options.dart.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi (${e.code}).';
    }
  }

  String handleGeneralException(dynamic e) {
    final str = e.toString().toLowerCase();
    if (str.contains('operation-not-allowed')) {
      return 'Metode Email/Password belum diaktifkan di Firebase Console. Buka Firebase Console > Authentication > Sign-in method > Aktifkan Email/Password.';
    }
    if (str.contains('api key not valid') || str.contains('ganti_dengan_api_key')) {
      return 'Kredensial Firebase Web/Android belum valid. Pastikan Email/Password diaktifkan di Firebase Console.';
    }
    if (str.contains('network') || str.contains('failed to fetch')) {
      return 'Gagal terhubung ke jaringan. Periksa koneksi internet Anda.';
    }
    return 'Terjadi kesalahan saat autentikasi: $e';
  }
}
