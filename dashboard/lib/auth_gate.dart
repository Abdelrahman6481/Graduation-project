import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'dashboard_shell.dart';
import 'dashboard_user.dart';
import 'login_page.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';

/// Watches the Firebase Auth session and decides what to show: the login page,
/// a "no role" message, or the dashboard for the signed-in account's role.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final User? user = snapshot.data;
        if (user == null) return const LoginPage();

        return FutureBuilder<DashboardUser?>(
          future: DashboardUser.load(user),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final DashboardUser? account = userSnapshot.data;
            if (account == null) {
              return _NoRolePage(email: user.email ?? '');
            }
            return DashboardShell(user: account);
          },
        );
      },
    );
  }
}

class _NoRolePage extends StatelessWidget {
  const _NoRolePage({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 16),
            Text('$email is not set up as a CIC Hub user yet.'),
            const SizedBox(height: 8),
            Text(context.l10n.askAnAdministratorToFinishTheAccountSetup),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => FirebaseAuth.instance.signOut(),
              child: Text(context.l10n.signOut),
            ),
          ],
        ),
      ),
    );
  }
}
