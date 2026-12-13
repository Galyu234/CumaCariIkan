import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:project_cumacariikan/core/routes/app_routes.dart';
import 'package:project_cumacariikan/core/theme/app_theme.dart';
import 'package:project_cumacariikan/core/constants/app_constants.dart';
import 'package:project_cumacariikan/providers/auth_provider.dart';
import 'package:project_cumacariikan/providers/scan_provider.dart';
import 'package:project_cumacariikan/providers/album_provider.dart';
import 'package:project_cumacariikan/providers/profile_provider.dart';
import 'package:project_cumacariikan/firebase_options.dart';

// # bagian inisialisasi aplikasi dan Firebase
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Kunci orientasi ke Portrait sesuai spesifikasi
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Inisialisasi Firebase secara aman
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization note (kredensial siap dikonfigurasi): $e');
  }

  runApp(const CumaCariIkanApp());
}

// # bagian registrasi MultiProvider dan konfigurasi routing
class CumaCariIkanApp extends StatelessWidget {
  const CumaCariIkanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ScanProvider()),
        ChangeNotifierProvider(create: (_) => AlbumProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRoutes.router,
      ),
    );
  }
}
