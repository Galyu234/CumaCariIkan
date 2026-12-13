import 'package:cloud_firestore/cloud_firestore.dart';

class AlbumItemModel {
  final String id;
  final String scanId;
  final DateTime addedAt;

  AlbumItemModel({
    required this.id,
    required this.scanId,
    required this.addedAt,
  });

  factory AlbumItemModel.fromMap(Map<String, dynamic> map, String id) {
    return AlbumItemModel(
      id: id,
      scanId: map['scanId'] ?? '',
      addedAt: (map['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'scanId': scanId,
      'addedAt': Timestamp.fromDate(addedAt),
    };
  }
}
