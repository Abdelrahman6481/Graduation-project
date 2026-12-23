import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// The signed-in account, resolved from `users/{uid}` - the same role document
/// the mobile app and the Firestore rules read.
class DashboardUser {
  final String uid;
  final String role; // 'admin' | 'instructor' | 'student'
  final String profileId;
  final String name;
  final String email;

  const DashboardUser({
    required this.uid,
    required this.role,
    required this.profileId,
    required this.name,
    required this.email,
  });

  bool get isAdmin => role == 'admin';
  bool get isInstructor => role == 'instructor';
  bool get isStudent => role == 'student';

  static Future<DashboardUser?> load(User user) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    if (!doc.exists) return null;
    final data = doc.data()!;
    return DashboardUser(
      uid: user.uid,
      role: (data['role'] ?? '').toString(),
      profileId: (data['profileId'] ?? '').toString(),
      name: (data['name'] ?? user.displayName ?? '').toString(),
      email: (user.email ?? data['email'] ?? '').toString(),
    );
  }
}
