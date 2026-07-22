import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;

import '../models/app_user.dart';
import '../services/firestore_service.dart';

class UserRepository {
  final FirestoreService _firestore;

  UserRepository(this._firestore);

  Stream<AppUser?> userStream(String uid) {
    return _firestore.userDocStream(uid).map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromFirestore(doc);
    });
  }

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String phone,
    required String motorcycle,
    required String community,
    required String bio,
  }) => _firestore.updateUserProfile(
    uid: uid,
    name: name,
    phone: phone,
    motorcycle: motorcycle,
    community: community,
    bio: bio,
  );

  Future<void> updatePhotoUrl({
    required String uid,
    required String photoUrl,
  }) => _firestore.updatePhotoUrl(uid: uid, photoUrl: photoUrl);

  Future<void> updateLastLocation({
    required String uid,
    required double latitude,
    required double longitude,
  }) => _firestore.updateLastLocation(
    uid: uid,
    location: GeoPoint(latitude, longitude),
  );
}
