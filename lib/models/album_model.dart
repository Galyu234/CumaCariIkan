import 'package:cloud_firestore/cloud_firestore.dart';

class AlbumModel {
  final String id;
  final String albumName;
  final String? description;
  final String? coverUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  int itemCount;

  AlbumModel({
    required this.id,
    required this.albumName,
    this.description,
    this.coverUrl,
    required this.createdAt,
    required this.updatedAt,
    this.itemCount = 0,
  });

  factory AlbumModel.fromMap(Map<String, dynamic> map, String id) {
    return AlbumModel(
      id: id,
      albumName: map['albumName'] ?? '',
      description: map['description'],
      coverUrl: map['coverUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      itemCount: map['itemCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'albumName': albumName,
      'description': description,
      'coverUrl': coverUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  AlbumModel copyWith({
    String? albumName,
    String? description,
    String? coverUrl,
    DateTime? updatedAt,
    int? itemCount,
  }) {
    return AlbumModel(
      id: id,
      albumName: albumName ?? this.albumName,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      itemCount: itemCount ?? this.itemCount,
    );
  }
}
