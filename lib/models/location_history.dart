import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/firestore_fields.dart';

/// Model untuk riwayat lokasi anggota touring
class LocationHistory {
  final String historyId;
  final String uid;
  final double latitude;
  final double longitude;
  final double speed;
  final double heading;
  final DateTime timestamp;

  const LocationHistory({
    this.historyId = '',
    required this.uid,
    required this.latitude,
    required this.longitude,
    this.speed = 0,
    this.heading = 0,
    required this.timestamp,
  });

  factory LocationHistory.fromMap(Map<String, dynamic> data, String docId) {
    DateTime tsToDate(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      return DateTime.now();
    }

    return LocationHistory(
      historyId: docId,
      uid: (data[FirestoreFields.uid] ?? '').toString(),
      latitude: (data[FirestoreFields.latitude] as num?)?.toDouble() ?? 0,
      longitude: (data[FirestoreFields.longitude] as num?)?.toDouble() ?? 0,
      speed: (data[FirestoreFields.speed] as num?)?.toDouble() ?? 0,
      heading: (data[FirestoreFields.heading] as num?)?.toDouble() ?? 0,
      timestamp: tsToDate(data[FirestoreFields.timestamp] ?? Timestamp.now()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      FirestoreFields.uid: uid,
      FirestoreFields.latitude: latitude,
      FirestoreFields.longitude: longitude,
      FirestoreFields.speed: speed,
      FirestoreFields.heading: heading,
      FirestoreFields.timestamp: Timestamp.fromDate(timestamp),
    };
  }

  /// Format kecepatan untuk ditampilkan
  String get speedFormatted {
    if (speed < 1) return '0 km/h';
    return '${speed.toStringAsFixed(0)} km/h';
  }

  /// Mendapatkan arah mata angin dari heading
  String get headingFormatted {
    if (heading < 22.5) return 'U';
    if (heading < 67.5) return 'TL';
    if (heading < 112.5) return 'T';
    if (heading < 157.5) return 'TG';
    if (heading < 202.5) return 'S';
    if (heading < 247.5) return 'BD';
    if (heading < 292.5) return 'B';
    if (heading < 337.5) return 'BL';
    return 'U';
  }
}
