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

  // Hide the status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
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
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorObservers: [observer],
      title: 'CIC Hub',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red.shade900),
        useMaterial3: true,
      ),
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
  }
}
