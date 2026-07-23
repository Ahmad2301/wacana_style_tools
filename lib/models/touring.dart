import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/firestore_fields.dart';

/// Status touring
enum TouringStatus {
  planning,
  ongoing,
  completed,
  cancelled;

  String get value {
    switch (this) {
      case TouringStatus.planning:
        return FirestoreFields.statusPlanning;
      case TouringStatus.ongoing:
        return FirestoreFields.statusOngoing;
      case TouringStatus.completed:
        return FirestoreFields.statusCompleted;
      case TouringStatus.cancelled:
        return FirestoreFields.statusCancelled;
    }
  }

  static TouringStatus fromString(String? status) {
    switch (status) {
      case 'ongoing':
        return TouringStatus.ongoing;
      case 'completed':
        return TouringStatus.completed;
      case 'cancelled':
        return TouringStatus.cancelled;
      default:
        return TouringStatus.planning;
    }
  }

  String get label {
    switch (this) {
      case TouringStatus.planning:
        return 'Direncanakan';
      case TouringStatus.ongoing:
        return 'Berlangsung';
      case TouringStatus.completed:
        return 'Selesai';
      case TouringStatus.cancelled:
        return 'Dibatalkan';
    }
  }
}

/// Data class untuk anggota touring dalam subcollection
class TouringMember {
  final String uid;
  final String role;
  final DateTime joinedAt;

  const TouringMember({
    required this.uid,
    this.role = 'member',
    required this.joinedAt,
  });

  factory TouringMember.fromMap(Map<String, dynamic> data) {
    DateTime? tsToDate(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      return null;
    }

    return TouringMember(
      uid: (data[FirestoreFields.uid] ?? '').toString(),
      role: (data[FirestoreFields.role] ?? 'member').toString(),
      joinedAt: tsToDate(data[FirestoreFields.joinedAt]) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      FirestoreFields.uid: uid,
      FirestoreFields.role: role,
      FirestoreFields.joinedAt: Timestamp.fromDate(joinedAt),
    };
  }
}

/// Model utama untuk Touring
/// Visibility touring
enum TouringVisibility {
  public,
  private;

  String get value {
    switch (this) {
      case TouringVisibility.public:
        return FirestoreFields.visibilityPublic;
      case TouringVisibility.private:
        return FirestoreFields.visibilityPrivate;
    }
  }

  static TouringVisibility fromString(String? visibility) {
    switch (visibility) {
      case 'public':
        return TouringVisibility.public;
      default:
        return TouringVisibility.private;
    }
  }

  String get label {
    switch (this) {
      case TouringVisibility.public:
        return 'Publik';
      case TouringVisibility.private:
        return 'Privat';
    }
  }
}

class Touring {
  final String touringId;
  final String title;
  final String description;
  final String destination;
  final String meetingPoint;
  final GeoPoint? meetingPointGeo;
  final String ownerUid;
  final TouringStatus status;
  final TouringVisibility visibility;
  final DateTime startTime;
  final DateTime? endTime;
  final DateTime? date;
  final DateTime? departureTime;
  final int maxMembers;
  final List<GeoPoint>? route;
  final GeoPoint? destinationGeo;
  final int memberCount;
  final DateTime createdAt;

  const Touring({
    required this.touringId,
    required this.title,
    this.description = '',
    required this.destination,
    required this.meetingPoint,
    this.meetingPointGeo,
    required this.ownerUid,
    this.status = TouringStatus.planning,
    this.visibility = TouringVisibility.public,
    required this.startTime,
    this.endTime,
    this.date,
    this.departureTime,
    this.maxMembers = 20,
    this.route,
    this.destinationGeo,
    this.memberCount = 0,
    required this.createdAt,
  });

  factory Touring.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    DateTime? tsToDate(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      return null;
    }

    return Touring(
      touringId: (data[FirestoreFields.touringId] ?? doc.id).toString(),
      title: (data[FirestoreFields.title] ?? '') as String,
      description: (data[FirestoreFields.description] ?? '') as String,
      destination: (data[FirestoreFields.destination] ?? '') as String,
      meetingPoint: (data[FirestoreFields.meetingPoint] ?? '') as String,
      meetingPointGeo: data[FirestoreFields.meetingPointGeo] as GeoPoint?,
      ownerUid: (data[FirestoreFields.ownerUid] ?? '').toString(),
      status: TouringStatus.fromString(data[FirestoreFields.status] as String?),
      visibility: TouringVisibility.fromString(
        data[FirestoreFields.visibility] as String?,
      ),
      startTime: tsToDate(data[FirestoreFields.startTime]) ?? DateTime.now(),
      endTime: tsToDate(data[FirestoreFields.endTime]),
      date: tsToDate(data[FirestoreFields.date]),
      departureTime: tsToDate(data[FirestoreFields.departureTime]),
      maxMembers: (data[FirestoreFields.maxMembers] ?? 20) as int,
      route: data[FirestoreFields.route] != null
          ? (data[FirestoreFields.route] as List<dynamic>)
                .map((e) => e as GeoPoint)
                .toList()
          : null,
      destinationGeo: data[FirestoreFields.destinationGeo] as GeoPoint?,
      memberCount:
          (data[FirestoreFields.members] as List<dynamic>?)?.length ?? 0,
      createdAt: tsToDate(data[FirestoreFields.createdAt]) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      FirestoreFields.touringId: touringId,
      FirestoreFields.title: title,
      FirestoreFields.description: description,
      FirestoreFields.destination: destination,
      FirestoreFields.meetingPoint: meetingPoint,
      if (meetingPointGeo != null)
        FirestoreFields.meetingPointGeo: meetingPointGeo,
      FirestoreFields.ownerUid: ownerUid,
      FirestoreFields.status: status.value,
      FirestoreFields.visibility: visibility.value,
      FirestoreFields.startTime: Timestamp.fromDate(startTime),
      if (endTime != null)
        FirestoreFields.endTime: Timestamp.fromDate(endTime!),
      if (date != null) FirestoreFields.date: Timestamp.fromDate(date!),
      if (departureTime != null)
        FirestoreFields.departureTime: Timestamp.fromDate(departureTime!),
      FirestoreFields.maxMembers: maxMembers,
      if (route != null) FirestoreFields.route: route,
      if (destinationGeo != null)
        FirestoreFields.destinationGeo: destinationGeo,
      FirestoreFields.createdAt: Timestamp.fromDate(createdAt),
    };
  }

  Touring copyWith({
    String? touringId,
    String? title,
    String? description,
    String? destination,
    String? meetingPoint,
    GeoPoint? meetingPointGeo,
    String? ownerUid,
    TouringStatus? status,
    TouringVisibility? visibility,
    DateTime? startTime,
    DateTime? endTime,
    DateTime? date,
    DateTime? departureTime,
    int? maxMembers,
    List<GeoPoint>? route,
    GeoPoint? destinationGeo,
    int? memberCount,
    DateTime? createdAt,
  }) {
    return Touring(
      touringId: touringId ?? this.touringId,
      title: title ?? this.title,
      description: description ?? this.description,
      destination: destination ?? this.destination,
      meetingPoint: meetingPoint ?? this.meetingPoint,
      meetingPointGeo: meetingPointGeo ?? this.meetingPointGeo,
      ownerUid: ownerUid ?? this.ownerUid,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      date: date ?? this.date,
      departureTime: departureTime ?? this.departureTime,
      maxMembers: maxMembers ?? this.maxMembers,
      route: route ?? this.route,
      destinationGeo: destinationGeo ?? this.destinationGeo,
      memberCount: memberCount ?? this.memberCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
