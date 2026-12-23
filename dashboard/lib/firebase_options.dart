import 'package:firebase_core/firebase_core.dart';

/// Web configuration for the CIC Hub dashboard.
///
/// A Flutter web app needs its own Firebase **Web** app registration; the
/// Android app in `google-services.json` is not usable here (its API key is
/// restricted to the Android package). Register it once:
///
///   Firebase console -> Project settings -> Your apps -> Add app -> Web
///
/// then paste the three empty values below. Nothing else in the dashboard
/// changes when you do.
const String kWebApiKey = '';
const String kWebAppId = '';
const String kWebAuthDomain = '';

/// These come from the same Firebase project the mobile app uses.
const String kWebProjectId = 'new-portal-666a3';
const String kWebStorageBucket = 'new-portal-666a3.firebasestorage.app';
const String kWebSenderId = '98383695536';

bool get hasWebConfig =>
    kWebApiKey.isNotEmpty && kWebAppId.isNotEmpty && kWebAuthDomain.isNotEmpty;

FirebaseOptions get webOptions => FirebaseOptions(
  apiKey: kWebApiKey,
  appId: kWebAppId,
  messagingSenderId: kWebSenderId,
  projectId: kWebProjectId,
  authDomain: kWebAuthDomain,
  storageBucket: kWebStorageBucket,
);
