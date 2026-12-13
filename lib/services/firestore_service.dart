import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:project_cumacariikan/core/constants/app_constants.dart';
import 'package:project_cumacariikan/models/user_model.dart';
import 'package:project_cumacariikan/models/scan_model.dart';
import 'package:project_cumacariikan/models/album_model.dart';
import 'package:project_cumacariikan/models/album_item_model.dart';

class FirestoreService {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  // # bagian operasi profil pengguna di Firestore
  // ---------------- USER OPERATIONS ----------------

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _firestore.collection(AppConstants.usersCollection).doc(uid);
  }

  Future<void> createUserProfile(UserModel user) async {
    try {
      await _userDoc(user.uid).set(user.toMap(), SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error creating user profile: $e');
      throw 'Gagal membuat profil pengguna di Firestore: $e';
    }
  }

  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _userDoc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, uid);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting user profile: $e');
      return null;
    }
  }

  Future<void> updateUserProfile({
    required String uid,
    required String name,
    String? email,
    String? photoUrl,
  }) async {
    try {
      final data = <String, dynamic>{
        'name': name,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (email != null && email.isNotEmpty) data['email'] = email;
      if (photoUrl != null && photoUrl.isNotEmpty) data['photoUrl'] = photoUrl;
      await _userDoc(uid).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error updating profile: $e');
      throw 'Gagal memperbarui profil: $e';
    }
  }

  // # bagian operasi riwayat scan dan favorit di Firestore
  // ---------------- SCAN OPERATIONS ----------------

  CollectionReference<Map<String, dynamic>> _scansCollection(String uid) {
    return _userDoc(uid).collection(AppConstants.scansCollection);
  }

  Future<String> addScan({
    required String uid,
    required ScanModel scan,
  }) async {
    try {
      final docRef = _scansCollection(uid).doc(scan.id);
      await docRef.set(scan.toMap(), SetOptions(merge: true));
      return docRef.id;
    } catch (e) {
      debugPrint('Error adding scan: $e');
      throw 'Gagal menyimpan hasil pemindaian: $e';
    }
  }

  Stream<List<ScanModel>> getScansStream(String uid) {
    return _scansCollection(uid)
        .snapshots()
        .map((snapshot) {
          final list = snapshot.docs
              .map((doc) => ScanModel.fromMap(doc.data(), doc.id))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<List<ScanModel>> getScans(String uid) async {
    final snapshot = await _scansCollection(uid).get();
    final list = snapshot.docs
        .map((doc) => ScanModel.fromMap(doc.data(), doc.id))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> updateScanFavorite({
    required String uid,
    required String scanId,
    required bool isFavorite,
    ScanModel? scan,
  }) async {
    try {
      if (scan != null) {
        await _scansCollection(uid)
            .doc(scanId)
            .set(scan.copyWith(isFavorite: isFavorite).toMap(), SetOptions(merge: true));
      } else {
        await _scansCollection(uid).doc(scanId).set(
          {'isFavorite': isFavorite},
          SetOptions(merge: true),
        );
      }
    } catch (e) {
      debugPrint('Error updating scan favorite: $e');
      rethrow;
    }
  }

  Future<void> deleteScan({
    required String uid,
    required String scanId,
  }) async {
    try {
      await _scansCollection(uid).doc(scanId).delete();
    } catch (e) {
      debugPrint('Error deleting scan: $e');
      throw 'Gagal menghapus hasil scan: $e';
    }
  }

  Future<void> deleteAllScans(String uid) async {
    try {
      final snapshots = await _scansCollection(uid).get();
      final batch = _firestore.batch();
      for (final doc in snapshots.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error clearing all scans: $e');
      throw 'Gagal menghapus seluruh riwayat scan: $e';
    }
  }

  // # bagian operasi album koleksi di Firestore
  // ---------------- ALBUM OPERATIONS ----------------

  CollectionReference<Map<String, dynamic>> _albumsCollection(String uid) {
    return _userDoc(uid).collection(AppConstants.albumsCollection);
  }

  Future<String> createAlbum({
    required String uid,
    required AlbumModel album,
  }) async {
    try {
      final docRef = _albumsCollection(uid).doc(album.id);
      await docRef.set(album.toMap());
      return docRef.id;
    } catch (e) {
      debugPrint('Error creating album: $e');
      throw 'Gagal membuat album baru: $e';
    }
  }

  Stream<List<AlbumModel>> getAlbumsStream(String uid) {
    return _albumsCollection(uid)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AlbumModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> updateAlbum({
    required String uid,
    required String albumId,
    required String albumName,
    String? description,
  }) async {
    try {
      await _albumsCollection(uid).doc(albumId).update({
        'albumName': albumName,
        'description': description,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error updating album: $e');
      throw 'Gagal memperbarui album: $e';
    }
  }

  Future<void> deleteAlbum({
    required String uid,
    required String albumId,
  }) async {
    try {
      // Delete all items inside this album
      final items = await _albumsCollection(uid).doc(albumId).collection(AppConstants.albumItemsCollection).get();
      final batch = _firestore.batch();
      for (final item in items.docs) {
        batch.delete(item.reference);
      }
      batch.delete(_albumsCollection(uid).doc(albumId));
      await batch.commit();
    } catch (e) {
      debugPrint('Error deleting album: $e');
      throw 'Gagal menghapus album: $e';
    }
  }

  // ---------------- ALBUM ITEMS OPERATIONS ----------------

  CollectionReference<Map<String, dynamic>> _albumItemsCollection(String uid, String albumId) {
    return _albumsCollection(uid).doc(albumId).collection(AppConstants.albumItemsCollection);
  }

  Future<void> addScanToAlbum({
    required String uid,
    required String albumId,
    required String scanId,
  }) async {
    try {
      final itemRef = _albumItemsCollection(uid, albumId).doc(scanId);
      await itemRef.set({
        'scanId': scanId,
        'addedAt': FieldValue.serverTimestamp(),
      });

      // Increment item count in album
      await _albumsCollection(uid).doc(albumId).update({
        'itemCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error adding to album: $e');
      throw 'Gagal menambahkan ikan ke album: $e';
    }
  }

  Future<void> removeScanFromAlbum({
    required String uid,
    required String albumId,
    required String scanId,
  }) async {
    try {
      await _albumItemsCollection(uid, albumId).doc(scanId).delete();

      // Decrement item count in album
      await _albumsCollection(uid).doc(albumId).update({
        'itemCount': FieldValue.increment(-1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error removing from album: $e');
      throw 'Gagal menghapus ikan dari album: $e';
    }
  }

  Stream<List<AlbumItemModel>> getAlbumItemsStream(String uid, String albumId) {
    return _albumItemsCollection(uid, albumId)
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AlbumItemModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // # bagian perhitungan statistik pengguna di Firestore
  // ---------------- USER STATISTICS ----------------

  Future<Map<String, dynamic>> getUserStats(String uid) async {
    try {
      final scans = await _scansCollection(uid).get();
      final totalScans = scans.docs.length;

      final identifiedScans = scans.docs.where(
        (d) => d.data()['status'] == AppConstants.statusFishIdentified,
      );

      final uniqueSpecies = identifiedScans
          .map((d) => d.data()['scientificName'] ?? d.data()['commonName'])
          .where((name) => name != null)
          .toSet()
          .length;

      return {
        'totalScans': totalScans,
        'totalIdentified': identifiedScans.length,
        'uniqueSpecies': uniqueSpecies,
      };
    } catch (e) {
      debugPrint('Error getting stats: $e');
      return {
        'totalScans': 0,
        'totalIdentified': 0,
        'uniqueSpecies': 0,
      };
    }
  }
}

