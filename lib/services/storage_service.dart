import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:project_cumacariikan/services/image_service.dart';

class StorageService {
  FirebaseStorage get _storage => FirebaseStorage.instance;

  // Menandai jika bucket Firebase Storage belum tersedia/aktif (misal 404) agar tidak memperlambat upload berikutnya
  static bool _storageUnavailable = false;

  // # bagian upload foto hasil scan (Firebase Storage dengan fallback base64 Firestore)
  // Upload Scan Image Bytes (Cross-platform: Web, Android, iOS)
  // Jika Firebase Storage tidak tersedia/gagal, otomatis mengembalikan thumbnail base64 agar foto tetap tersimpan permanen di Firestore.
  Future<String> uploadScanImageBytes({
    required String uid,
    required String scanId,
    required Uint8List bytes,
  }) async {
    if (!_storageUnavailable) {
      try {
        final ref = _storage.ref().child('users/$uid/scans/$scanId.jpg');
        final metadata = SettableMetadata(
          contentType: 'image/jpeg',
          customMetadata: {'uploadedBy': uid, 'scanId': scanId},
        );

        final uploadTask = ref.putData(bytes, metadata);
        final snapshot = await uploadTask.timeout(const Duration(seconds: 3));
        return await snapshot.ref.getDownloadURL().timeout(const Duration(seconds: 3));
      } catch (e) {
        debugPrint('Storage scan upload unavailable, menggunakan fallback thumbnail Firestore: $e');
        _storageUnavailable = true;
      }
    }

    return ImageService.compressToDataUri(bytes, maxDimension: 420, quality: 65);
  }

  // # bagian upload foto profil (Firebase Storage dengan fallback base64 Firestore)
  // Upload Profile Image Bytes (Cross-platform)
  // Jika Firebase Storage tidak tersedia/gagal, otomatis mengembalikan thumbnail base64 agar foto profil tetap tersimpan di Firestore.
  Future<String> uploadProfileImageBytes({
    required String uid,
    required Uint8List bytes,
  }) async {
    if (!_storageUnavailable) {
      try {
        final ref = _storage.ref().child('users/$uid/profile/profile.jpg');
        final metadata = SettableMetadata(contentType: 'image/jpeg');

        final uploadTask = ref.putData(bytes, metadata);
        final snapshot = await uploadTask.timeout(const Duration(seconds: 3));
        return await snapshot.ref.getDownloadURL().timeout(const Duration(seconds: 3));
      } catch (e) {
        debugPrint('Storage profile upload unavailable, menggunakan fallback thumbnail Firestore: $e');
        _storageUnavailable = true;
      }
    }

    final dataUri = await ImageService.compressToDataUri(
      bytes,
      maxDimension: 256,
      quality: 70,
    );
    if (dataUri.isEmpty) {
      throw 'Gagal memproses foto profil. Coba pilih foto dengan ukuran lebih kecil.';
    }
    return dataUri;
  }

  // # bagian hapus foto dari Storage
  // Delete Scan Image
  Future<void> deleteScanImage({
    required String uid,
    required String scanId,
  }) async {
    if (_storageUnavailable) return;
    try {
      final ref = _storage.ref().child('users/$uid/scans/$scanId.jpg');
      await ref.delete();
    } catch (e) {
      debugPrint('Failed to delete image: $e');
    }
  }
}
