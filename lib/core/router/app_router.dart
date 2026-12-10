import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../features/about/about_screen.dart';
import '../../features/admin/auth/login_screen.dart';
import '../../features/admin/dashboard/dashboard_screen.dart';
import '../../features/admin/literatur/literatur_admin_screen.dart';
import '../../features/admin/literatur/literatur_form_screen.dart';
import '../../features/admin/pengelola/pengelola_form_screen.dart';
import '../../features/admin/pengelola/pengelola_screen.dart';
import '../../features/admin/profile/change_password_screen.dart';
import '../../features/admin/profile/profile_screen.dart';
import '../../features/reader/home/home_screen.dart';
import '../../features/reader/literatur/literatur_screen.dart';
import '../../features/reader/ocr/ocr_result_screen.dart';
import '../../features/reader/ocr/scan_ocr_screen.dart';
import '../../features/reader/qr/scan_qr_screen.dart';
import '../../features/reader/status/status_screen.dart';

/// Rute admin yang hanya boleh dibuka Admin Utama.
bool _needsUtama(String path) =>
    path == '/admin/pengelola/baru' ||
    (path.startsWith('/admin/pengelola/') && path != '/admin/pengelola');

final routerProvider = Provider<GoRouter>((ref) {
  // Memicu evaluasi ulang redirect saat sesi atau profil berubah.
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(authUserIdProvider, (_, _) => refresh.value++)
    ..listen(currentPengelolaProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    // Aplikasi selalu dibuka di mode pembaca, walau sesi admin tersimpan.
    initialLocation: '/',
    refreshListenable: refresh,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final path = state.uri.path;
      if (!path.startsWith('/admin')) return null;

      final userId =
          ref.read(authUserIdProvider).value ?? ref.read(authRepositoryProvider).currentUserId;
      final profileAsync = ref.read(currentPengelolaProvider);
      final profile = profileAsync.value;
      final profileResolved = profileAsync.hasValue && !profileAsync.isLoading;
      final isLogin = path == '/admin/login';

      if (userId == null) return isLogin ? null : '/admin/login';
      if (isLogin) return profile != null ? '/admin' : null;
      if (profileResolved && profile == null) return '/admin/login';
      if (_needsUtama(path) && profile != null && !profile.isUtama) {
        return '/admin/pengelola';
      }
      return null;
    },
    errorBuilder: (context, state) => const HomeScreen(),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
      GoRoute(
        path: '/literatur',
        builder: (_, state) => LiteraturScreen(
          // `key` baru agar QR berikutnya selalu membuka buku yang dipindai.
          key: ValueKey(state.uri.toString()),
          initialId: state.uri.queryParameters['id'],
          autoplay: state.uri.queryParameters['putar'] == '1',
        ),
      ),
      GoRoute(path: '/ocr', builder: (_, _) => const ScanOcrScreen()),
      GoRoute(path: '/ocr/hasil', builder: (_, _) => const OcrResultScreen()),
      GoRoute(path: '/qr', builder: (_, _) => const ScanQrScreen()),
      GoRoute(path: '/status', builder: (_, _) => const StatusScreen()),
      GoRoute(path: '/tentang', builder: (_, _) => const AboutScreen()),
      GoRoute(path: '/admin/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/admin', builder: (_, _) => const DashboardScreen()),
      GoRoute(path: '/admin/literatur', builder: (_, _) => const LiteraturAdminScreen()),
      GoRoute(path: '/admin/literatur/baru', builder: (_, _) => const LiteraturFormScreen()),
      GoRoute(
        path: '/admin/literatur/:id',
        builder: (_, state) => LiteraturFormScreen(id: state.pathParameters['id']),
      ),
      GoRoute(path: '/admin/pengelola', builder: (_, _) => const PengelolaScreen()),
      GoRoute(path: '/admin/pengelola/baru', builder: (_, _) => const PengelolaFormScreen()),
      GoRoute(
        path: '/admin/pengelola/:id',
        builder: (_, state) => PengelolaFormScreen(id: state.pathParameters['id']),
      ),
      GoRoute(path: '/admin/profil', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/admin/profil/sandi', builder: (_, _) => const ChangePasswordScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
