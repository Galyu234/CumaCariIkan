import 'package:cloud_firestore/cloud_firestore.dart';

class ScanModel {
  final String id;
  final String imageUrl;
  final String status; // FISH_IDENTIFIED, UNCERTAIN, NOT_FISH
  final String? commonName;
  final String? scientificName;
  final String? family;
  final String? habitat; // Freshwater, Saltwater, Brackish
  final String? confidenceLevel; // high, medium, low
  final double? confidencePercentage; // 0.0 - 100.0
  final String? description;
  final List<String> physicalTraits;
  final String? distribution;
  final String? typicalSize;
  final String? conservationStatus;
  final List<String> interestingFacts;
  final bool isFavorite;
  final DateTime createdAt;

  ScanModel({
    required this.id,
    required this.imageUrl,
    required this.status,
    this.commonName,
    this.scientificName,
    this.family,
    this.habitat,
    this.confidenceLevel,
    this.confidencePercentage,
    this.description,
    this.physicalTraits = const [],
    this.distribution,
    this.typicalSize,
    this.conservationStatus,
    this.interestingFacts = const [],
    this.isFavorite = false,
    required this.createdAt,
  });

  bool get isFishIdentified => status == 'FISH_IDENTIFIED';
  bool get isUncertain => status == 'UNCERTAIN';
  bool get isNotFish => status == 'NOT_FISH';

  String get displayName {
    if (isFishIdentified && commonName != null) return commonName!;
    if (isUncertain) return commonName ?? 'Tidak Diketahui';
    return 'Bukan Ikan';
  }

  String get confidenceLabel {
    if (confidencePercentage != null) {
      return '${confidencePercentage!.toStringAsFixed(1)}%';
    }
    switch (confidenceLevel) {
      case 'high':
        return 'Tinggi';
      case 'medium':
        return 'Sedang';
      case 'low':
        return 'Rendah';
      default:
        return 'Tidak tersedia';
    }
  }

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

  String get statusLabel {
    switch (status) {
      case 'FISH_IDENTIFIED':
        return 'Teridentifikasi';
      case 'UNCERTAIN':
        return 'Tidak Pasti';
      case 'NOT_FISH':
        return 'Bukan Ikan';
      default:
        return status;
    }
  }

  ScanModel copyWith({
    String? id,
    String? imageUrl,
    String? status,
    String? commonName,
    String? scientificName,
    String? family,
    String? habitat,
    String? confidenceLevel,
    double? confidencePercentage,
    String? description,
    List<String>? physicalTraits,
    String? distribution,
    String? typicalSize,
    String? conservationStatus,
    List<String>? interestingFacts,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return ScanModel(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      commonName: commonName ?? this.commonName,
      scientificName: scientificName ?? this.scientificName,
      family: family ?? this.family,
      habitat: habitat ?? this.habitat,
      confidenceLevel: confidenceLevel ?? this.confidenceLevel,
      confidencePercentage: confidencePercentage ?? this.confidencePercentage,
      description: description ?? this.description,
      physicalTraits: physicalTraits ?? this.physicalTraits,
      distribution: distribution ?? this.distribution,
      typicalSize: typicalSize ?? this.typicalSize,
      conservationStatus: conservationStatus ?? this.conservationStatus,
      interestingFacts: interestingFacts ?? this.interestingFacts,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory ScanModel.fromMap(Map<String, dynamic> map, String id) {
    return ScanModel(
      id: id,
      imageUrl: map['imageUrl'] ?? '',
      status: map['status'] ?? 'NOT_FISH',
      commonName: map['commonName'],
      scientificName: map['scientificName'],
      family: map['family'],
      habitat: map['habitat'],
      confidenceLevel: map['confidenceLevel'],
      confidencePercentage: (map['confidencePercentage'] as num?)?.toDouble(),
      description: map['description'],
      physicalTraits: List<String>.from(map['physicalTraits'] ?? []),
      distribution: map['distribution'],
      typicalSize: map['typicalSize'],
      conservationStatus: map['conservationStatus'],
      interestingFacts: List<String>.from(map['interestingFacts'] ?? []),
      isFavorite: map['isFavorite'] == true,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'imageUrl': imageUrl,
      'status': status,
      'commonName': commonName,
      'scientificName': scientificName,
      'family': family,
      'habitat': habitat,
      'confidenceLevel': confidenceLevel,
      'confidencePercentage': confidencePercentage,
      'description': description,
      'physicalTraits': physicalTraits,
      'distribution': distribution,
      'typicalSize': typicalSize,
      'conservationStatus': conservationStatus,
      'interestingFacts': interestingFacts,
      'isFavorite': isFavorite,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
