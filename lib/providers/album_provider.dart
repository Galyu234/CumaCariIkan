import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:project_cumacariikan/models/album_model.dart';
import 'package:project_cumacariikan/services/firestore_service.dart';

class AlbumProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final Uuid _uuid = const Uuid();

  final List<AlbumModel> _albums = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AlbumModel> get albums => _albums;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // # bagian pembuatan dan pengelolaan album koleksi di Firestore
  // Create Album
  Future<bool> createAlbum({
    required String uid,
    required String name,
    String? description,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newAlbum = AlbumModel(
        id: _uuid.v4(),
        albumName: name,
        description: description,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        itemCount: 0,
      );

      await _firestoreService.createAlbum(uid: uid, album: newAlbum);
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

  // Add Scan to Album
  Future<bool> addScanToAlbum({
    required String uid,
    required String albumId,
    required String scanId,
  }) async {
    try {
      await _firestoreService.addScanToAlbum(
        uid: uid,
        albumId: albumId,
        scanId: scanId,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Remove Scan from Album
  Future<bool> removeScanFromAlbum({
    required String uid,
    required String albumId,
    required String scanId,
  }) async {
    try {
      await _firestoreService.removeScanFromAlbum(
        uid: uid,
        albumId: albumId,
        scanId: scanId,
      );
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete Album
  Future<bool> deleteAlbum({
    required String uid,
    required String albumId,
  }) async {
    try {
      await _firestoreService.deleteAlbum(uid: uid, albumId: albumId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}
