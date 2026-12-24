import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:cic_hub/l10n/l10n.dart';

/// Outcome of a sign-in attempt.
class AuthResult {
  final bool success;

  /// 'admin' | 'instructor' | 'student'
  final String? userType;

  /// The profile document (admins / instructors / students) plus its id and uid.
  final Map<String, dynamic>? userData;

  final String? message;

  /// A stable identifier for the failure ('banned', 'invalid-credential', ...),
  /// so the screens can show the reason in the user's language instead of the
  /// English text in [message].
  final String? code;

  const AuthResult({
    required this.success,
    this.userType,
    this.userData,
    this.message,
    this.code,
  });

  /// The reason for the failure, in the language the app is running in.
  String localizedMessage(AppLocalizations l10n) {
    switch (code) {
      case 'not-set-up':
        return l10n.authNotSetUp;
      case 'missing-role':
        return l10n.authMissingRole;
      case 'profile-missing':
        return l10n.authProfileMissing;
      case 'banned':
        return l10n.yourAccountHasBeenBannedPleaseContactAdmin;
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return l10n.authInvalidCredentials;
      case 'invalid-email':
        return l10n.authInvalidEmail;
      case 'user-disabled':
        return l10n.authUserDisabled;
      case 'too-many-requests':
        return l10n.authTooManyRequests;
      case 'network-request-failed':
        return l10n.authNetworkError;
      default:
        return message ?? l10n.authLoginFailed;
    }
  }
}

/// Sign-in backed by Firebase Authentication.
///
/// Passwords are never stored in Firestore. Firebase Auth checks them, and the
/// app reads who the user is from `users/{uid}`:
///
///     { role: 'student' | 'instructor' | 'admin', profileId: '<doc id>' }
///
/// `profileId` points at the matching document in students/ instructors/
/// admins/, so the rest of the app keeps using the ids it already uses.
/// The same document is what firestore.rules reads to decide permissions.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentUser => _auth.currentUser;

  Future<AuthResult> login(String email, String password) async {
    final String normalizedEmail = email.trim();
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: normalizedEmail,
        password: password,
      );

      final User user = credential.user!;
      final DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        await _auth.signOut();
        return AuthResult(
          success: false,
          code: 'not-set-up',
          message:
              'This account is not set up in the app yet. Please contact the administration.',
        );
      }

      final Map<String, dynamic> userData = userDoc.data()!;
      final String role = (userData['role'] ?? '').toString();
      final String profileId = (userData['profileId'] ?? '').toString();
      final String collection = _collectionForRole(role);

      if (collection.isEmpty || profileId.isEmpty) {
        await _auth.signOut();
        return AuthResult(
          success: false,
          code: 'missing-role',
          message:
              'This account is missing its role. Please contact the administration.',
        );
      }

      final DocumentSnapshot<Map<String, dynamic>> profileDoc =
          await _firestore.collection(collection).doc(profileId).get();

      if (!profileDoc.exists) {
        await _auth.signOut();
        return AuthResult(
          success: false,
          code: 'profile-missing',
          message:
              'Your profile could not be found. Please contact the administration.',
        );
      }

      final Map<String, dynamic> profile = profileDoc.data()!;

      if (role == 'student' && profile['isBanned'] == true) {
        await _auth.signOut();
        return AuthResult(
          success: false,
          code: 'banned',
          message: 'Your account has been banned. Please contact admin.',
        );
      }

      try {
        await profileDoc.reference.update({
          'lastLogin': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        // lastLogin is cosmetic - never block a valid sign-in on it.
        if (kDebugMode) {
          debugPrint('Could not update lastLogin: $e');
        }
      }

      return AuthResult(
        success: true,
        userType: role,
        userData: {...profile, 'id': profileId, 'uid': user.uid},
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(
        success: false,
        code: e.code,
        message: _messageForCode(e.code),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Login error: $e');
      }
      return AuthResult(
        success: false,
        code: 'unknown',
        message: 'Login failed: $e',
      );
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Sends the Firebase "reset your password" email.
  Future<bool> sendPasswordReset(String email) async {
    final String normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty) return false;
    try {
      await _auth.sendPasswordResetEmail(email: normalizedEmail);
      return true;
    } on FirebaseAuthException catch (e) {
      if (kDebugMode) {
        debugPrint('Password reset failed: ${e.code}');
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Password reset failed: $e');
      }
      return false;
    }
  }

  String _collectionForRole(String role) {
    switch (role) {
      case 'admin':
        return 'admins';
      case 'instructor':
        return 'instructors';
      case 'student':
        return 'students';
      default:
        return '';
    }
  }

  String _messageForCode(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'user-disabled':
        return 'This account has been disabled. Please contact the administration.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a few minutes and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your connection and try again.';
      default:
        return 'Invalid email or password';
    }
  }
}
