import 'package:cloud_firestore/cloud_firestore.dart';

import '../config/constants.dart';
import '../config/firestore_fields.dart';

class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection(AppConstants.usersCollection);

  CollectionReference<Map<String, dynamic>> get _tourings =>
      _db.collection(AppConstants.touringsCollection);

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _db.collection(AppConstants.notificationsCollection);

  CollectionReference<Map<String, dynamic>> get _gallery =>
      _db.collection(AppConstants.galleryCollection);

  // ===================== USER METHODS =====================

  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
    required String motorcycle,
    required String phone,
    required String community,
    required String bio,
    required String photoUrl,
    required String role,
    required bool isPremium,
  }) async {
    final now = Timestamp.now();

    await _users.doc(uid).set({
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
      FirestoreFields.createdAt: now,
      FirestoreFields.updatedAt: now,
      FirestoreFields.lastLogin: now,
    });
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> userDocStream(String uid) {
    return _users.doc(uid).snapshots();
  }

  Future<Map<String, dynamic>?> getUserDocOnce({required String uid}) async {
    final snap = await _users.doc(uid).get();
    return snap.data();
  }

  Future<void> updateUserProfile({
    required String uid,
    String? name,
    String? phone,
    String? motorcycle,
    String? community,
    String? bio,
  }) async {
    final updateData = <String, dynamic>{
      FirestoreFields.updatedAt: Timestamp.now(),
    };

    if (name != null) updateData[FirestoreFields.name] = name.trim();
    if (phone != null) updateData[FirestoreFields.phone] = phone.trim();
    if (motorcycle != null) {
      updateData[FirestoreFields.motorcycle] = motorcycle.trim();
    }
    if (community != null) {
      updateData[FirestoreFields.community] = community.trim();
    }
    if (bio != null) updateData[FirestoreFields.bio] = bio.trim();

    await _users.doc(uid).update(updateData);
  }

  Future<void> updatePhotoUrl({
    required String uid,
    required String photoUrl,
  }) async {
    await _users.doc(uid).update({
      FirestoreFields.photoUrl: photoUrl,
      FirestoreFields.updatedAt: Timestamp.now(),
    });
  }

  Future<void> updateLastLocation({
    required String uid,
    required GeoPoint location,
  }) async {
    await _users.doc(uid).update({
      FirestoreFields.lastLocation: location,
      FirestoreFields.updatedAt: Timestamp.now(),
    });
  }

  Future<void> updateLastLogin({required String uid}) async {
    await _users.doc(uid).update({FirestoreFields.lastLogin: Timestamp.now()});
  }

  // ===================== TOURING METHODS =====================

  Future<String> createTouring(Map<String, dynamic> touringData) async {
    final docRef = await _tourings.add(touringData);
    await docRef.update({FirestoreFields.touringId: docRef.id});
    return docRef.id;
  }

  Future<void> updateTouring({
    required String touringId,
    required Map<String, dynamic> data,
  }) async {
    await _tourings.doc(touringId).update(data);
  }

  Future<void> deleteTouring(String touringId) async {
    // Hapus semua subcollection members
    final members = await _tourings
        .doc(touringId)
        .collection(FirestoreFields.members)
        .get();
    for (final doc in members.docs) {
      await doc.reference.delete();
    }
    // Hapus semua subcollection messages
    final messages = await _tourings
        .doc(touringId)
        .collection(AppConstants.messagesCollection)
        .get();
    for (final doc in messages.docs) {
      await doc.reference.delete();
    }
    // Hapus touring
    await _tourings.doc(touringId).delete();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> touringDocStream(
    String touringId,
  ) {
    return _tourings.doc(touringId).snapshots();
  }

  Future<Map<String, dynamic>?> getTouringDocOnce({
    required String touringId,
  }) async {
    final snap = await _tourings.doc(touringId).get();
    return snap.data();
  }

  /// Mendapatkan touring terbaru dengan limit
  Future<List<Map<String, dynamic>>> getRecentTourings({int limit = 10}) async {
    final snap = await _tourings
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  /// Stream untuk touring yang sedang aktif
  Stream<QuerySnapshot<Map<String, dynamic>>> activeTouringsStream() {
    return _tourings
        .where(FirestoreFields.status, isEqualTo: FirestoreFields.statusOngoing)
        .orderBy(FirestoreFields.createdAt, descending: true)
        .snapshots();
  }

  // ===================== MEMBER METHODS (SUBCOLLECTION) =====================

  CollectionReference<Map<String, dynamic>> _members(String touringId) =>
      _tourings.doc(touringId).collection(FirestoreFields.members);

  Future<void> addMember({
    required String touringId,
    required String uid,
    required String role,
  }) async {
    await _members(touringId).doc(uid).set({
      FirestoreFields.uid: uid,
      FirestoreFields.role: role,
      FirestoreFields.joinedAt: Timestamp.now(),
    });

    // Update member count di dokumen touring
    final memberCount = await _members(touringId).count().get();
    await _tourings.doc(touringId).update({
      FirestoreFields.members: memberCount.count,
    });
  }

  Future<void> removeMember({
    required String touringId,
    required String uid,
  }) async {
    await _members(touringId).doc(uid).delete();

    // Update member count
    final memberCount = await _members(touringId).count().get();
    await _tourings.doc(touringId).update({
      FirestoreFields.members: memberCount.count,
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> membersStream(String touringId) {
    return _members(touringId).snapshots();
  }

  Future<List<Map<String, dynamic>>> getMembers(String touringId) async {
    final snap = await _members(touringId).get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  /// Cek apakah user sudah join touring
  Future<bool> isMember({
    required String touringId,
    required String uid,
  }) async {
    final doc = await _members(touringId).doc(uid).get();
    return doc.exists;
  }

  // ===================== MESSAGE METHODS (SUBCOLLECTION) =====================

  CollectionReference<Map<String, dynamic>> _messages(String touringId) =>
      _tourings.doc(touringId).collection(AppConstants.messagesCollection);

  Future<String> sendMessage({
    required String touringId,
    required Map<String, dynamic> messageData,
  }) async {
    final docRef = await _messages(touringId).add(messageData);
    await docRef.update({FirestoreFields.messageId: docRef.id});
    return docRef.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> messagesStream(
    String touringId, {
    int limit = 50,
  }) {
    return _messages(touringId)
        .orderBy(FirestoreFields.createdAt, descending: false)
        .limit(limit)
        .snapshots();
  }

  Future<void> markMessageRead({
    required String touringId,
    required String messageId,
    required String uid,
  }) async {
    await _messages(touringId).doc(messageId).update({
      FirestoreFields.readBy: FieldValue.arrayUnion([uid]),
    });
  }

  // ===================== NOTIFICATION METHODS =====================

  Future<String> createNotification(Map<String, dynamic> notifData) async {
    final docRef = await _notifications.add(notifData);
    await docRef.update({FirestoreFields.notificationId: docRef.id});
    return docRef.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> userNotificationsStream(
    String uid, {
    int limit = 10,
  }) {
    return _notifications
        .where(FirestoreFields.receiverUid, isEqualTo: uid)
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(limit)
        .snapshots();
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _notifications.doc(notificationId).update({
      FirestoreFields.isReadNotif: true,
    });
  }

  Future<void> markAllNotificationsRead(String uid) async {
    final snap = await _notifications
        .where(FirestoreFields.receiverUid, isEqualTo: uid)
        .where(FirestoreFields.isReadNotif, isEqualTo: false)
        .get();

    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {FirestoreFields.isReadNotif: true});
    }
    await batch.commit();
  }

  // ===================== GALLERY METHODS =====================

  Future<String> addGalleryImage({
    required String touringId,
    required String imageUrl,
    required String uploadedBy,
    String? caption,
  }) async {
    final docRef = await _gallery.add({
      FirestoreFields.touringId: touringId,
      FirestoreFields.imageUrl: imageUrl,
      FirestoreFields.uploadedBy: uploadedBy,
      if (caption != null) FirestoreFields.caption: caption,
      FirestoreFields.createdAt: Timestamp.now(),
    });
    await docRef.update({FirestoreFields.imageId: docRef.id});
    return docRef.id;
  }

  Future<void> deleteGalleryImage(String imageId) async {
    await _gallery.doc(imageId).delete();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> galleryStream(
    String touringId, {
    int limit = 20,
  }) {
    return _gallery
        .where(FirestoreFields.touringId, isEqualTo: touringId)
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Query helper untuk mengambil data sekali (hemat read)
  Future<List<Map<String, dynamic>>> getGalleryPhotos(
    String touringId, {
    int limit = 20,
  }) async {
    final snap = await _gallery
        .where(FirestoreFields.touringId, isEqualTo: touringId)
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  // ===================== LIVE LOCATION METHODS =====================

  /// Update lokasi anggota di subcollection members
  Future<void> updateMemberLocation({
    required String touringId,
    required String uid,
    required double latitude,
    required double longitude,
    String memberStatus = FirestoreFields.memberStatusActive,
    double? speed,
    double? heading,
    double? batteryLevel,
    bool? isOffRoute,
    int? stoppedDuration,
    bool? isAtMeetingPoint,
    bool? isAtDestination,
  }) async {
    final updateData = <String, dynamic>{
      FirestoreFields.latitude: latitude,
      FirestoreFields.longitude: longitude,
      FirestoreFields.lastUpdate: Timestamp.now(),
      FirestoreFields.memberStatus: memberStatus,
    };

    if (speed != null) updateData[FirestoreFields.speed] = speed;
    if (heading != null) updateData[FirestoreFields.heading] = heading;
    if (batteryLevel != null) {
      updateData[FirestoreFields.batteryLevel] = batteryLevel;
    }
    if (isOffRoute != null) {
      updateData[FirestoreFields.isOffRoute] = isOffRoute;
    }
    if (stoppedDuration != null) {
      updateData[FirestoreFields.stoppedDuration] = stoppedDuration;
    }
    if (isAtMeetingPoint != null) {
      updateData[FirestoreFields.isAtMeetingPoint] = isAtMeetingPoint;
    }
    if (isAtDestination != null) {
      updateData[FirestoreFields.isAtDestination] = isAtDestination;
    }

    await _members(touringId).doc(uid).update(updateData);
  }

  /// Stream lokasi semua anggota dalam touring
  Stream<QuerySnapshot<Map<String, dynamic>>> memberLocationStream(
    String touringId,
  ) {
    return _members(touringId).snapshots();
  }

  /// Simpan riwayat lokasi
  Future<void> saveLocationHistory({
    required String touringId,
    required String uid,
    required double latitude,
    required double longitude,
    double speed = 0,
    double heading = 0,
  }) async {
    await _tourings
        .doc(touringId)
        .collection(FirestoreFields.locationHistory)
        .add({
          FirestoreFields.uid: uid,
          FirestoreFields.latitude: latitude,
          FirestoreFields.longitude: longitude,
          FirestoreFields.speed: speed,
          FirestoreFields.heading: heading,
          FirestoreFields.timestamp: Timestamp.now(),
        });
  }

  /// Dapatkan riwayat lokasi anggota
  Stream<QuerySnapshot<Map<String, dynamic>>> locationHistoryStream({
    required String touringId,
    required String uid,
    int limit = 50,
  }) {
    return _tourings
        .doc(touringId)
        .collection(FirestoreFields.locationHistory)
        .where(FirestoreFields.uid, isEqualTo: uid)
        .orderBy(FirestoreFields.timestamp, descending: true)
        .limit(limit)
        .snapshots();
  }

  /// Cek apakah invite code sudah digunakan
  Future<bool> isInviteCodeTaken(String code) async {
    final snap = await _tourings
        .where(FirestoreFields.inviteCode, isEqualTo: code)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }

  /// Cari touring berdasarkan invite code
  Future<Map<String, dynamic>?> findTouringByInviteCode(String code) async {
    final snap = await _tourings
        .where(FirestoreFields.inviteCode, isEqualTo: code)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return snap.docs.first.data();
  }

  /// Mendapatkan touring publik yang aktif (untuk daftar publik)
  Future<List<Map<String, dynamic>>> getPublicTourings({int limit = 20}) async {
    final snap = await _tourings
        .where(
          FirestoreFields.status,
          whereIn: [
            FirestoreFields.statusPlanning,
            FirestoreFields.statusOngoing,
          ],
        )
        .orderBy(FirestoreFields.createdAt, descending: true)
        .limit(limit)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  // ===================== GENERAL PURPOSE =====================

  // ===================== CHECKPOINT METHODS (NEW) =====================

  CollectionReference<Map<String, dynamic>> _checkpoints(String touringId) =>
      _tourings.doc(touringId).collection(AppConstants.checkpointsCollection);

  Future<String> createCheckpoint({
    required String touringId,
    required String name,
    required String type,
    required double latitude,
    required double longitude,
    required String createdBy,
  }) async {
    final docRef = await _checkpoints(touringId).add({
      'touringId': touringId,
      'name': name,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'createdBy': createdBy,
      'createdAt': FieldValue.serverTimestamp(),
      'isActive': true,
    });
    await docRef.update({'checkpointId': docRef.id});
    return docRef.id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> checkpointsStream(
    String touringId,
  ) {
    return _checkpoints(touringId)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  Future<void> deactivateCheckpoint({
    required String touringId,
    required String checkpointId,
  }) async {
    await _checkpoints(touringId).doc(checkpointId).update({'isActive': false});
  }

  // ===================== WAYPOINT & ROUTE METHODS (NEW) =====================

  Future<void> updateWaypoints({
    required String touringId,
    required List<Map<String, dynamic>> waypoints,
  }) async {
    await _tourings.doc(touringId).update({
      FirestoreFields.waypoints: waypoints,
    });
  }

  Future<void> updateRoutePolyline({
    required String touringId,
    required List<GeoPoint> polyline,
    double? estimatedDistance,
    int? estimatedDuration,
  }) async {
    final data = <String, dynamic>{FirestoreFields.routePolyline: polyline};
    if (estimatedDistance != null) {
      data[FirestoreFields.estimatedDistance] = estimatedDistance;
    }
    if (estimatedDuration != null) {
      data[FirestoreFields.estimatedDuration] = estimatedDuration;
    }
    await _tourings.doc(touringId).update(data);
  }

  /// Mendapatkan referensi koleksi dinamis
  CollectionReference<Map<String, dynamic>> collection(String name) {
    return _db.collection(name);
  }

  /// Menjalankan batch write
  WriteBatch batch() => _db.batch();

  /// Mendapatkan timestamp server
  Timestamp get serverTimestamp => Timestamp.now();
}
