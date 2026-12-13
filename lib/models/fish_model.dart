import 'package:cloud_firestore/cloud_firestore.dart';

class FishModel {
  final String id;
  final String commonName;
  final String scientificName;
  final String? family;
  final String? habitat;
  final String? description;
  final String? distribution;
  final String? typicalSize;
  final String? conservationStatus;
  final String? imageUrl;
  final String? source;
  final DateTime? updatedAt;

  FishModel({
    required this.id,
    required this.commonName,
    required this.scientificName,
    this.family,
    this.habitat,
    this.description,
    this.distribution,
    this.typicalSize,
    this.conservationStatus,
    this.imageUrl,
    this.source,
    this.updatedAt,
  });

  String get habitatLabel {
    switch (habitat) {
      case 'Freshwater':
        return 'Air Tawar';
      case 'Saltwater':
        return 'Air Laut';
      case 'Brackish':
        return 'Air Payau';
      default:
        return habitat ?? 'Tidak tersedia';
    }
  }

  factory FishModel.fromMap(Map<String, dynamic> map, String id) {
    return FishModel(
      id: id,
      commonName: map['commonName'] ?? '',
      scientificName: map['scientificName'] ?? '',
      family: map['family'],
      habitat: map['habitat'],
      description: map['description'],
      distribution: map['distribution'],
      typicalSize: map['typicalSize'],
      conservationStatus: map['conservationStatus'],
      imageUrl: map['imageUrl'],
      source: map['source'],
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'commonName': commonName,
      'scientificName': scientificName,
      'family': family,
      'habitat': habitat,
      'description': description,
      'distribution': distribution,
      'typicalSize': typicalSize,
      'conservationStatus': conservationStatus,
      'imageUrl': imageUrl,
      'source': source,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }
}
