import 'package:firebase_auth/firebase_auth.dart';

import '../config/constants.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirestoreService _firestore;

  AuthService({FirebaseAuth? auth, required FirestoreService firestoreService})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestoreService;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> login({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.updateLastLogin(uid: user.uid);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String motorcycle,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = cred.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-created',
        message: 'Firebase Auth user tidak dibuat.',
      );
    }

    await _firestore.createUserProfile(
      uid: user.uid,
      name: name.trim(),
      email: user.email ?? email.trim(),
      phone: '',
      motorcycle: motorcycle.trim(),
      community: AppConstants.defaultCommunity,
      bio: AppConstants.defaultBio,
      photoUrl: AppConstants.defaultPhotoUrl,
      role: AppConstants.defaultRole,
      isPremium: false,
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
