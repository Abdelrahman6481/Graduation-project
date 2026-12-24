import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Who is allowed to read a course's content.
///
///   courseMembers/{courseId}/students/{uid}
///     uid, courseId, studentId, status, addedAt, addedBy
///
/// Firestore rules cannot follow the `courseRegistrations` query that decides
/// enrolment, so membership is written as its own document: one `exists()` call
/// on this path is something a rule can do. Every place that creates a
/// registration also writes the membership.
class CourseMembership {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// The signed-in user, for documents a student writes about themselves.
  static String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  static DocumentReference<Map<String, dynamic>> reference(
    String courseId,
    String uid,
  ) {
    return _firestore
        .collection('courseMembers')
        .doc(courseId)
        .collection('students')
        .doc(uid);
  }

  /// The document a registration writes next to the registration itself.
  /// `merge` keeps the original `addedAt` when a student re-registers.
  static Map<String, dynamic> document({
    required String courseId,
    required String uid,
    dynamic studentId,
    String status = 'active',
    String? addedBy,
  }) {
    return {
      'uid': uid,
      'courseId': courseId,
      'studentId': studentId?.toString() ?? '',
      'status': status,
      'addedAt': FieldValue.serverTimestamp(),
      'addedBy': addedBy ?? uid,
    };
  }

  /// Adds a membership outside a batch, for the staff screens that write one
  /// student at a time.
  static Future<void> add(
    String courseId, {
    required String uid,
    dynamic studentId,
    String status = 'active',
  }) async {
    await reference(courseId, uid).set(
      document(
        courseId: courseId,
        uid: uid,
        studentId: studentId,
        status: status,
        addedBy: currentUid,
      ),
      SetOptions(merge: true),
    );
  }
}
