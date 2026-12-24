import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'pages/auth/splash_screen.dart';
import 'pages/auth/login.dart';
import 'pages/auth/prelogin.dart';
import 'pages/student/home.dart';
import 'pages/auth/instructor_login.dart';
import 'pages/admin/admin_home.dart';
import 'l10n/l10n.dart';
import 'services/app_settings.dart';
import 'theme/app_theme.dart';

Future<void> testFirebaseConnection() async {
  try {
    await FirebaseAnalytics.instance.logEvent(
      name: 'app_opened',
      parameters: {'test_time': DateTime.now().toString()},
    );
    if (kDebugMode) {
      debugPrint('Firebase connection test successful!');
    }
  } catch (e) {
    if (kDebugMode) {
      debugPrint('Firebase connection test failed: $e');
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // App Check: Firebase AI Logic requires it, and the same tokens protect
  // Firestore and Auth once enforcement is turned on in the console.
  // Debug builds use the debug provider; the token it prints in the logs must
  // be added under App Check -> Apps -> Manage debug tokens.
  await FirebaseAppCheck.instance.activate(
    providerAndroid:
        kDebugMode
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
    providerApple:
        kDebugMode ? const AppleDebugProvider() : const AppleDeviceCheckProvider(),
  );

  // Log a test event to Firebase Analytics
  await testFirebaseConnection();

  // The language and the colour scheme the user picked last time. Both fall
  // back to the phone's own settings when nothing was picked.
  await AppSettings.instance.load();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(
    analytics: analytics,
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (BuildContext context, Widget? _) {
        final AppSettings settings = AppSettings.instance;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorObservers: [observer],
          title: 'CIC Hub',
          // Arabic and English, following the phone until the user picks one in
          // Settings. Directionality (RTL for Arabic) comes from the locale.
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          initialRoute: '/',
          routes: {
            '/': (context) => const SplashScreen(),
            '/login': (context) => const LoginPage(),
            '/prelogin': (context) => const PreLoginPage(),
            '/instructor-login': (context) => const InstructorLoginPage(),
            '/home':
                (context) => const HomePage(
                  userType: 'student',
                  user: {'name': 'Guest Student'},
                ),
            '/admin-home':
                (context) => const AdminHomePage(admin: {'name': 'Admin'}),
          },
        );
      },
    );
  }
}
