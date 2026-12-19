import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:fitlife/pages/dashboard/home.dart';
import 'package:fitlife/pages/dashboard/bmi_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_theme.dart';
import 'pages/auth/login.dart';
import 'pages/auth/register.dart';
import 'pages/auth/forgot_password_screen.dart';
import 'pages/auth/reset_password_screen.dart';
import 'pages/dashboard/profile_page.dart';
import 'pages/splash/onboarding.dart';
import 'pages/scan/scan_barcode_screen.dart';
import 'pages/scan/scan_history_screen.dart';
import 'pages/lokasi/lokasi_olahraga_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';
import 'services/download_notification_service.dart';

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//       statusBarBrightness: Brightness.light,
//       systemNavigationBarColor: Color(0xFFF8FAFC),
//       systemNavigationBarIconBrightness: Brightness.dark,
//     ),
//   );
//   runApp(const FitLifeApp());
// }
//
//
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // --- SISIPKAN BLOK INI ---
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
    await windowManager.ensureInitialized();
    WindowOptions windowOptions = const WindowOptions(
      size: Size(390, 844), // Rasio layar HP
      center: true,
      title: 'FitLife Mobile Preview',
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }
  // -------------------------

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFFF8FAFC),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const FitLifeApp());
  DownloadNotificationService().initialize();
}

class FitLifeApp extends StatelessWidget {
  const FitLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FitLife.id',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      scrollBehavior: const _SmoothScrollBehavior(),
      initialRoute: '/check',
      routes: {
        '/check': (context) => const AuthCheckScreen(),
        '/splash': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/reset-password': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          final token = args is Map ? args['token'] as String? : null;
          return ResetPasswordScreen(initialToken: token);
        },
        '/home': (context) => const Home(),
        '/profile': (context) => const ProfilePage(),
        '/scan': (context) => const ScanBarcodeScreen(),
        '/scan-history': (context) => const ScanHistoryScreen(),
        '/lokasi': (context) =>
            LocationOlahragaPage(onBack: () => Navigator.pop(context)),
        '/bmi': (context) => BmiPage(onBack: () => Navigator.pop(context)),
      },
    );
  }
}

class _SmoothScrollBehavior extends MaterialScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }
}

/// Screen that checks if user is logged in, then redirects
class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    // Tunggu frame pertama selesai di-build sebelum melakukan navigasi
    await Future.delayed(Duration.zero);
    if (!mounted) return;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

    if (!hasSeenOnboarding) {
      Navigator.pushReplacementNamed(context, '/splash');
    } else {
      // Always go to home, login state is handled within the Home tab
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF8FFFA),
      body: Center(child: CircularProgressIndicator(color: Color(0xFF20603D))),
    );
  }
}
