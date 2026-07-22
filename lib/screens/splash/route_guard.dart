import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/login/login_screen.dart';
import '../auth/register/register_screen.dart';
import '../dashboard/dashboard_screen.dart';
import 'splash_screen.dart';

import '../../providers/auth_provider.dart';

/// RouteGuard adalah root widget aplikasi.
/// Menggunakan Stream dari authStateProvider untuk menentukan halaman yang ditampilkan.
/// RouteGuard SELALU berada di widget tree sehingga authStateChanges() tetap terpantau.
class RouteGuard extends ConsumerWidget {
  const RouteGuard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authStateProvider);

    return authAsync.when(
      data: (user) {
        if (user == null) {
          // Jika user null, tampilkan auth stack (Login/Register)
          // dalam nested Navigator agar RouteGuard tetap hidup di widget tree.
          // Ketika authState berubah (login/register sukses atau logout),
          // RouteGuard rebuild dan mengganti seluruh auth stack dengan DashboardScreen.
          return _AuthNavigator();
        }
        return const DashboardScreen();
      },
      // Saat loading (Firebase masih inisialisasi / auth state belum siap),
      // tampilkan SplashScreen yang menarik
      loading: () => const SplashScreen(),
      // Jika ada error, tetap arahkan ke LoginScreen agar user bisa login
      error: (e, _) {
        debugPrint('RouteGuard error: $e');
        return const LoginScreen();
      },
    );
  }
}

/// Nested Navigator untuk menangani navigasi antara LoginScreen dan RegisterScreen.
/// RouteGuard tetap hidup di widget tree sehingga authStateChanges() tetap terpantau.
class _AuthNavigator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        Widget page;
        switch (settings.name) {
          case '/register':
            page = const RegisterScreen();
            break;
          case '/login':
          default:
            page = const LoginScreen();
            break;
        }
        return MaterialPageRoute(builder: (_) => page);
      },
      onPopPage: (route, result) => route.didPop(result),
    );
  }
}
