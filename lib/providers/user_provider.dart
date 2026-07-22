import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import 'providers.dart';
import 'auth_provider.dart';

final userDocProvider = StreamProvider.autoDispose<AppUser?>((ref) {
  final authAsync = ref.watch(authStateProvider);

  final user = authAsync.asData?.value;

  if (user == null) {
    // Mengembalikan Stream.value(null) agar DashboardScreen mendapat
    // event data(null) dan bisa menampilkan "Profil tidak ditemukan"
    // daripada terjebak di loading state selamanya.
    return Stream<AppUser?>.value(null);
  }

  final repo = ref.watch(userRepositoryProvider);
  return repo.userStream(user.uid);
});

final currentUidProvider = Provider<String?>((ref) {
  final authAsync = ref.watch(authStateProvider);
  return authAsync.maybeWhen(data: (u) => u?.uid, orElse: () => null);
});
