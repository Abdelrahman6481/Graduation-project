import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// A sign-in account that was just created for a student.
class ProvisionedAccount {
  final String uid;
  final String profileId;

  const ProvisionedAccount({required this.uid, required this.profileId});
}

/// Creates sign-in accounts from the dashboard.
///
/// The same approach the mobile app uses: `createUserWithEmailAndPassword`
/// signs the current user out, so the work runs on a throwaway secondary
/// Firebase app that is deleted afterwards and the admin stays signed in.
///
/// It writes the role document the app and the rules read:
///
///     users/{uid}  { role, profileId, name, email, createdAt, createdBy }
class AccountService {
  static const String _secondaryAppName = 'cic_hub_dashboard_provisioning';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<ProvisionedAccount> createAccount({
    required String role, // 'student' | 'instructor' | 'admin'
    required String name,
    required String email,
    required String password,
    String? profileId,
  }) async {
    final String normalizedEmail = email.trim();

    FirebaseApp secondaryApp;
    try {
      secondaryApp = Firebase.app(_secondaryAppName);
    } catch (_) {
      secondaryApp = await Firebase.initializeApp(
        name: _secondaryAppName,
        options: Firebase.app().options,
      );
    }

    try {
      final FirebaseAuth secondaryAuth = FirebaseAuth.instanceFor(
        app: secondaryApp,
      );
      final UserCredential credential = await secondaryAuth
          .createUserWithEmailAndPassword(
            email: normalizedEmail,
            password: password,
          );

      final User user = credential.user!;
      await user.updateDisplayName(name);

      final String resolvedProfileId =
          (profileId == null || profileId.isEmpty) ? user.uid : profileId;

      await _firestore.collection('users').doc(user.uid).set({
        'role': role,
        'profileId': resolvedProfileId,
        'name': name,
        'email': normalizedEmail,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': FirebaseAuth.instance.currentUser?.uid,
      });

      await secondaryAuth.signOut();
      return ProvisionedAccount(uid: user.uid, profileId: resolvedProfileId);
    } finally {
      await secondaryApp.delete();
    }
  }
}
