import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'app_theme.dart';
import 'auth_gate.dart';
import 'firebase_options.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!hasWebConfig) {
    runApp(const SetupNeededApp());
    return;
  }

  await Firebase.initializeApp(options: webOptions);
  // The language and colour scheme picked last time; both fall back to the
  // browser's own settings.
  await AppSettings.instance.load();
  runApp(const DashboardApp());
}

class DashboardApp extends StatelessWidget {
  const DashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppSettings.instance,
      builder: (BuildContext context, Widget? _) {
        final AppSettings settings = AppSettings.instance;
        return MaterialApp(
          title: 'CIC Hub Dashboard',
          debugShowCheckedModeBanner: false,
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          home: const AuthGate(),
        );
      },
    );
  }
}

/// Shown when the Firebase web app has not been registered yet. The dashboard
/// cannot talk to Firestore without it, and failing loudly here is better than
/// a blank screen.
class SetupNeededApp extends StatelessWidget {
  const SetupNeededApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.oneStepLeft,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(context.l10n.dashboardSetupBody),
                  const SizedBox(height: 16),
                  const Text('1. Firebase console -> Project settings -> Your apps -> Add app -> Web.'),
                  const Text('2. Copy the web config into lib/firebase_options.dart.'),
                  const SizedBox(height: 16),
                  Text(context.l10n.everythingElseAuthRolesAndTheQueriesIs,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
