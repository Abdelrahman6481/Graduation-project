# Firebase AI Logic + App Check

> **بالعربي:** شات الـ AI بقى بيمر على Firebase AI Logic، فمفيش مفتاح Gemini جوه التطبيق خلاص.
> الكود جاهز ومتأكد إنه بيتبني (0 errors). فاضل خطوتين في الـ console بتاعك: تشغّل AI Logic
> وتختار Gemini Developer API (من غير فلوس)، وتسجّل التطبيق في App Check وتحط الـ debug token.

The app used to call the Gemini REST API straight from the phone with an API key
compiled into the APK. Anyone who unzipped the app had the key. Now the call goes
through Firebase AI Logic: Firebase authenticates the app, App Check proves the
request comes from your app, and the usage is billed to the project - no key in
the binary.

## What changed

| File | Change |
| --- | --- |
| `pubspec.yaml` | Added `firebase_ai: ^5.3.0` and `firebase_app_check: ^0.5.3`. Upgraded the Firebase stack that AI Logic needs: `firebase_core 5.3.0`, `firebase_auth 7.2.0`, `cloud_firestore 7.3.0`, `firebase_analytics 13.2.0`. SDK floor is now Dart `^3.12.0` (Flutter 3.47 or newer; verified on Flutter 3.50.4 / Dart 3.14.4). |
| `lib/services/chat_service.dart` | Rewritten on `firebase_ai`: `FirebaseAI.googleAI().generativeModel(model: 'gemini-4-hydrogen')` then `generateContent([Content.text(message)])`. No URL, no key, no retry loop against a REST endpoint. |
| `lib/main.dart` | Activates App Check right after `Firebase.initializeApp()`: Play Integrity / DeviceCheck in release, the debug provider in debug builds. |

`gemini-4-hydrogen` is the current general-use model and does not need billing
enabled on the project. It is named once, at the top of `chat_service.dart`.

## What you have to do in the Firebase console

Project: `new-portal-666a3`, Android app `com.example.cic_hub`.

1. ~~Turn on AI Logic.~~ **Already done** on the project: AI Logic is enabled with the
   **Gemini Developer API** provider (the no-cost one, not Agent Platform / Vertex AI),
   and App Check enforcement is on for AI Logic only. The AI Logic dashboard now lists
   `com.example.cic_hub` as *Unregistered* for App Check - that is the next step.
   Optional: the setup wizard also switched on **AI monitoring**; it shows no data and
   costs nothing until the app sends traffic, and it can be turned off on that tab.
2. **Register the app for App Check.** Security -> App Check -> Apps -> the Android
   app -> Play Integrity. Firebase also wants the app's **SHA-256** fingerprint:
   Project settings -> Your apps -> Add fingerprint. Get it with
   `cd android && ./gradlew signingReport`.
3. **Add the debug token.** Run a debug build once, watch the log for
   `Enter this debug secret into the allow list in the Firebase Console for your project:`
   and paste that token into App Check -> Apps -> (three dots) -> Manage debug tokens.
   Until you do, every AI call from a debug build is rejected.

## Will App Check break the builds he already has?

* **Old debug builds:** their Gemini calls stop as soon as the leaked key is revoked,
  which has to happen anyway. App Check does not change that - those builds talk to the
  REST API, not to AI Logic.
* **New debug builds:** AI Logic rejects them until the debug token above is registered.
  Firestore and Auth keep working, because App Check enforcement for those products stays
  off.
* **Release builds:** the app is currently signed with the debug key
  (`android/app/build.gradle.kts`: `signingConfig = signingConfigs.getByName("debug")`).
  Play Integrity will not attest a release build signed like that, so a release APK needs
  a real upload key first. Until then, test AI on debug builds with the debug token.

## Do not turn on enforcement for everything yet

App Check enforcement for Firestore, Auth and Storage is a separate switch. Turn it on
only after the new build is installed on the phones that matter - any client that does
not send App Check tokens stops working the moment you flip it.
