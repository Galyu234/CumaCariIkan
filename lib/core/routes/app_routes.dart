import 'package:go_router/go_router.dart';
import 'package:project_cumacariikan/features/auth/splash_screen.dart';
import 'package:project_cumacariikan/features/auth/login_screen.dart';
import 'package:project_cumacariikan/features/auth/register_screen.dart';
import 'package:project_cumacariikan/features/auth/forgot_password_screen.dart';
import 'package:project_cumacariikan/features/scanner/scanner_screen.dart';
import 'package:project_cumacariikan/features/scanner/image_preview_screen.dart';
import 'package:project_cumacariikan/features/scanner/scan_result_screen.dart';
import 'package:project_cumacariikan/features/collection/create_album_screen.dart';
import 'package:project_cumacariikan/features/collection/album_detail_screen.dart';
import 'package:project_cumacariikan/features/fish_detail/fish_detail_screen.dart';
import 'package:project_cumacariikan/features/profile/edit_profile_screen.dart';
import 'package:project_cumacariikan/features/profile/settings_screen.dart';
import 'package:project_cumacariikan/navigation/main_navigation.dart';

class AppRoutes {
  AppRoutes._();

  // # bagian daftar route aplikasi
  // Route paths
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String scanner = '/scanner';
  static const String imagePreview = '/image-preview';
  static const String scanResult = '/scan-result';
  static const String albumDetail = '/album-detail';
  static const String createAlbum = '/create-album';
  static const String fishDetail = '/fish-detail';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';

  // # bagian konfigurasi GoRouter
  static final GoRouter router = GoRouter(
    initialLocation: splash,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: home,
        builder: (context, state) => const MainNavigation(),
      ),
      GoRoute(
        path: scanner,
        builder: (context, state) => const ScannerScreen(),
      ),
      GoRoute(
        path: imagePreview,
        builder: (context, state) {
          final imagePath = state.extra as String? ?? '';
          return ImagePreviewScreen(imagePath: imagePath);
        },
      ),
      GoRoute(
        path: scanResult,
        builder: (context, state) {
          final scanId = state.extra as String? ?? '';
          return ScanResultScreen(scanId: scanId);
        },
      ),
      GoRoute(
        path: albumDetail,
        builder: (context, state) {
          final albumId = state.extra as String? ?? '';
          return AlbumDetailScreen(albumId: albumId);
        },
      ),
      GoRoute(
        path: createAlbum,
        builder: (context, state) => const CreateAlbumScreen(),
      ),
      GoRoute(
        path: fishDetail,
        builder: (context, state) {
          final scanId = state.extra as String? ?? '';
          return FishDetailScreen(scanId: scanId);
        },
      ),
      GoRoute(
        path: editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}

