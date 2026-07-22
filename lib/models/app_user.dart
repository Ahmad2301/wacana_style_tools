import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/firestore_fields.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String motorcycle;
  final String community;
  final String bio;
  final String photoUrl;
  final String role;
  final bool isPremium;
  final GeoPoint? lastLocation;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLogin;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone = '',
    this.motorcycle = '',
    this.community = 'Wacana Style',
    this.bio = '',
    this.photoUrl = '',
    this.role = 'user',
    this.isPremium = false,
    this.lastLocation,
    this.createdAt,
    this.updatedAt,
    this.lastLogin,
  });

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};

    DateTime? tsToDate(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is DateTime) return v;
      return null;
    }

    return AppUser(
      uid: (data[FirestoreFields.uid] ?? doc.id).toString(),
      name: (data[FirestoreFields.name] ?? '') as String,
      email: (data[FirestoreFields.email] ?? '') as String,
      phone: (data[FirestoreFields.phone] ?? '') as String,
      motorcycle: (data[FirestoreFields.motorcycle] ?? '') as String,
      community: (data[FirestoreFields.community] ?? 'Wacana Style') as String,
      bio: (data[FirestoreFields.bio] ?? '') as String,
      photoUrl: (data[FirestoreFields.photoUrl] ?? '').toString(),
      role: (data[FirestoreFields.role] ?? 'user').toString(),
      isPremium: (data[FirestoreFields.isPremium] ?? false) as bool,
      lastLocation: data[FirestoreFields.lastLocation] as GeoPoint?,
      createdAt: tsToDate(data[FirestoreFields.createdAt]),
      updatedAt: tsToDate(data[FirestoreFields.updatedAt]),
      lastLogin: tsToDate(data[FirestoreFields.lastLogin]),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      FirestoreFields.uid: uid,
      FirestoreFields.name: name,
      FirestoreFields.email: email,
      FirestoreFields.phone: phone,
      FirestoreFields.motorcycle: motorcycle,
      FirestoreFields.community: community,
      FirestoreFields.bio: bio,
      FirestoreFields.photoUrl: photoUrl,
      FirestoreFields.role: role,
      FirestoreFields.isPremium: isPremium,
      if (lastLocation != null) FirestoreFields.lastLocation: lastLocation,
      if (createdAt != null)
        FirestoreFields.createdAt: Timestamp.fromDate(createdAt!),
      if (updatedAt != null)
        FirestoreFields.updatedAt: Timestamp.fromDate(updatedAt!),
      if (lastLogin != null)
        FirestoreFields.lastLogin: Timestamp.fromDate(lastLogin!),
    };
  }

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? motorcycle,
    String? community,
    String? bio,
    String? photoUrl,
    String? role,
    bool? isPremium,
    GeoPoint? lastLocation,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      motorcycle: motorcycle ?? this.motorcycle,
      community: community ?? this.community,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      isPremium: isPremium ?? this.isPremium,
      lastLocation: lastLocation ?? this.lastLocation,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}
