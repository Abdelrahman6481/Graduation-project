import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!hasWebConfig) {
    runApp(const SetupNeededApp());
    return;
  }

  await Firebase.initializeApp(options: webOptions);
  runApp(const DashboardApp());
}

class DashboardApp extends StatelessWidget {
  const DashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CIC Hub Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red.shade900),
        useMaterial3: true,
      ),
      home: const AuthGate(),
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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red.shade900),
        useMaterial3: true,
      ),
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
                  Text(
                    'One step left',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'The dashboard needs its own Firebase Web App registration '
                    'before it can sign anyone in.',
                  ),
                  const SizedBox(height: 16),
                  const Text('1. Firebase console -> Project settings -> Your apps -> Add app -> Web.'),
                  const Text('2. Copy the web config into lib/firebase_options.dart.'),
                  const SizedBox(height: 16),
                  const Text(
                    'Everything else - auth, roles and the queries - is already wired.',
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
