import 'package:firebase_core/firebase_core.dart';

/// Web configuration for the CIC Hub dashboard.
///
/// A Flutter web app needs its own Firebase **Web** app registration; the
/// Android app in `google-services.json` is not usable here (its API key is
/// restricted to the Android package). Register it once:
///
///   Firebase console -> Project settings -> Your apps -> Add app -> Web
///
/// The values below come from the Web app "cic_hub dashboard" registered on
/// 24 Dec 2026. A Firebase web API key is not a secret - it identifies the
/// project and is protected by the Authorized domains list in Authentication ->
/// Settings. Add your hosting domain there before you deploy.
const String kWebApiKey = 'AIzaSyDF4XVVmodRbCf2MdFkVu11IBpFbKy3oV4';
const String kWebAppId = '1:98383695536:web:391677fa491e15bcd9b575';
const String kWebAuthDomain = 'new-portal-666a3.firebaseapp.com';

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
