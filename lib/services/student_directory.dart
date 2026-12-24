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

  /// The document written to `studentUids/{studentId}`.
  ///
  /// Same shape the migration script (`tool/migrate_to_firebase_auth.js`)
  /// writes, so the app and the script agree on what the index holds.
  static Map<String, dynamic> indexDocument({
    required String uid,
    required String name,
  }) {
    return {
      'uid': uid,
      'name': name,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Records which Auth uid owns [studentId].
  ///
  /// Every place that creates a student has to call this: staff screens stamp
  /// `studentUid` on the documents they write with [uidFor], and the rules only
  /// let a student read a document whose `studentUid` is their own. A student
  /// without an index entry therefore cannot see their attendance, results or
  /// notifications. The cache is updated too, so the rest of the session sees
  /// the new mapping immediately.
  static Future<void> writeIndex({
    required dynamic studentId,
    required String uid,
    required String name,
  }) async {
    final String key = studentId.toString().trim();
    final String trimmedUid = uid.trim();
    if (key.isEmpty || trimmedUid.isEmpty) return;

    await FirebaseFirestore.instance
        .collection('studentUids')
        .doc(key)
        .set(indexDocument(uid: trimmedUid, name: name));
    _cache[key] = trimmedUid;
  }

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
