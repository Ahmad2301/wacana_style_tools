import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _service;

  AuthRepository(this._service);

  Stream<User?> authStateChanges() => _service.authStateChanges();

  Future<void> login({required String email, required String password}) =>
      _service.login(email: email, password: password);

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String motorcycle,
  }) => _service.register(
    name: name,
    email: email,
    password: password,
    motorcycle: motorcycle,
  );

  Future<void> logout() => _service.logout();
}
