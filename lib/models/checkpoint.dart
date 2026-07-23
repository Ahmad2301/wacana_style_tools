import 'package:cloud_firestore/cloud_firestore.dart';

/// Model untuk Checkpoint dalam Touring
///
/// Leader dapat membuat checkpoint seperti:
/// - SPBU
/// - Rest Area
/// - Masjid
/// - Rumah Makan
/// - Pos Polisi
/// - Bengkel
class Checkpoint {
  final String checkpointId;
  final String touringId;
  final String name;
  final String checkpointType;
  final double latitude;
  final double longitude;
  final String createdBy;
  final DateTime createdAt;
  final bool isActive;

  const Checkpoint({
    this.checkpointId = '',
    required this.touringId,
    required this.name,
    required this.checkpointType,
    required this.latitude,
    required this.longitude,
    required this.createdBy,
    required this.createdAt,
    this.isActive = true,
  });

  factory Checkpoint.fromMap(Map<String, dynamic> data, String docId) {
    DateTime tsToDate(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      return DateTime.now();
    }

    return Checkpoint(
      checkpointId: docId,
      touringId: (data['touringId'] ?? '').toString(),
      name: (data['name'] ?? '').toString(),
      checkpointType: (data['type'] ?? 'other').toString(),
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      createdBy: (data['createdBy'] ?? '').toString(),
      createdAt: tsToDate(data['createdAt']),
      isActive: (data['isActive'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'touringId': touringId,
      'name': name,
      'type': checkpointType,
      'latitude': latitude,
      'longitude': longitude,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
    };
  }

  Checkpoint copyWith({
    String? checkpointId,
    String? touringId,
    String? name,
    String? checkpointType,
    double? latitude,
    double? longitude,
    String? createdBy,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Checkpoint(
      checkpointId: checkpointId ?? this.checkpointId,
      touringId: touringId ?? this.touringId,
      name: name ?? this.name,
      checkpointType: checkpointType ?? this.checkpointType,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  /// Menampilkan icon untuk tipe checkpoint
  String get icon {
    switch (checkpointType) {
      case 'spbu':
        return '⛽';
      case 'rest_area':
        return '🅿️';
      case 'masjid':
        return '🕌';
      case 'rumah_makan':
        return '🍽️';
      case 'pos_polisi':
        return '🚔';
      case 'bengkel':
        return '🔧';
      default:
        return '📍';
    }
  }

  /// Menampilkan label untuk tipe checkpoint
  String get label {
    switch (checkpointType) {
      case 'spbu':
        return 'SPBU';
      case 'rest_area':
        return 'Rest Area';
      case 'masjid':
        return 'Masjid';
      case 'rumah_makan':
        return 'Rumah Makan';
      case 'pos_polisi':
        return 'Pos Polisi';
      case 'bengkel':
        return 'Bengkel';
      default:
        return 'Checkpoint';
    }
  }
}
