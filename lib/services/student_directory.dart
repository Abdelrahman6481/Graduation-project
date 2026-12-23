import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Maps the numeric student id used across the app to the Firebase Auth uid
/// that owns that student.
///
/// Documents that belong to a student carry a `studentUid` field so Firestore
/// rules can check ownership directly (`resource.data.studentUid ==
/// request.auth.uid`), which is the only comparison rules can prove for a
/// query. Staff screens that write on behalf of a student use [uidFor] to fill
/// that field in.
class StudentDirectory {
  static final Map<String, String> _cache = {};

  /// The uid of the signed-in user, or null when nobody is signed in.
  static String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  /// The uid of the signed-in student, for documents a student writes.
  static String? get currentStudentUid => currentUid;

  /// Looks up the uid that owns [studentId]. Cached for the session.
  static Future<String?> uidFor(dynamic studentId) async {
    final String key = studentId.toString();
    final String? cached = _cache[key];
    if (cached != null) return cached;

    try {
      final DocumentSnapshot<Map<String, dynamic>> doc =
          await FirebaseFirestore.instance
              .collection('studentUids')
              .doc(key)
              .get();
      final String? uid = doc.data()?['uid']?.toString();
      if (uid != null && uid.isNotEmpty) {
        _cache[key] = uid;
        return uid;
      }
    } catch (_) {
      // A missing mapping is not fatal: the document is written without a
      // studentUid and the backfill script fills it in later.
    }
    return null;
  }
}
