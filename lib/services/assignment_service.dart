import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// The assignment lifecycle: instructors create an assignment, students submit,
/// instructors grade.
///
///   assignments/{assignmentId}
///     courseId, title, description, dueAt, maxPoints, published, createdAt
///   submissions/{submissionId}
///     assignmentId, courseId, studentId, studentUid, text, fileUrl,
///     submittedAt, score, feedback, gradedAt, gradedBy, status
class AssignmentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  Stream<List<Map<String, dynamic>>> assignmentsStream(
    String courseId, {
    bool onlyPublished = false,
  }) {
    Query<Map<String, dynamic>> query = _firestore
        .collection('assignments')
        .where('courseId', isEqualTo: courseId);
    if (onlyPublished) {
      query = query.where('published', isEqualTo: true);
    }
    return query.snapshots().map((snapshot) {
      final items =
          snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data()})
              .toList();
      items.sort(
        (a, b) => ((b['createdAt'] ?? '') as Object).toString().compareTo(
          ((a['createdAt'] ?? '') as Object).toString(),
        ),
      );
      return items;
    });
  }

  Future<void> createAssignment({
    required String courseId,
    required String title,
    required String description,
    required DateTime dueAt,
    required int maxPoints,
    required bool published,
  }) async {
    await _firestore.collection('assignments').add({
      'courseId': courseId,
      'title': title.trim(),
      'description': description.trim(),
      'dueAt': Timestamp.fromDate(dueAt),
      'maxPoints': maxPoints,
      'published': published,
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': _uid,
    });
  }

  Future<void> deleteAssignment(String assignmentId) async {
    final submissions =
        await _firestore
            .collection('submissions')
            .where('assignmentId', isEqualTo: assignmentId)
            .get();
    final batch = _firestore.batch();
    for (final doc in submissions.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(_firestore.collection('assignments').doc(assignmentId));
    await batch.commit();
  }

  Stream<List<Map<String, dynamic>>> submissionsStream(String assignmentId) {
    return _firestore
        .collection('submissions')
        .where('assignmentId', isEqualTo: assignmentId)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => {'id': doc.id, ...doc.data()})
                  .toList(),
        );
  }

  /// The signed-in student's own submission for one assignment, if any.
  Stream<Map<String, dynamic>?> mySubmissionStream(String assignmentId) {
    final uid = _uid;
    if (uid == null) return Stream.value(null);
    return _firestore
        .collection('submissions')
        .where('assignmentId', isEqualTo: assignmentId)
        .where('studentUid', isEqualTo: uid)
        .limit(1)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.isEmpty
                  ? null
                  : {'id': snapshot.docs.first.id, ...snapshot.docs.first.data()},
        );
  }

  Future<void> submit({
    required String assignmentId,
    required String courseId,
    required String studentId,
    required String text,
    required String fileUrl,
    String? existingSubmissionId,
  }) async {
    final data = {
      'assignmentId': assignmentId,
      'courseId': courseId,
      'studentId': studentId,
      'studentUid': _uid,
      'text': text.trim(),
      'fileUrl': fileUrl.trim(),
      'submittedAt': FieldValue.serverTimestamp(),
      'status': 'submitted',
    };

    if (existingSubmissionId == null) {
      await _firestore.collection('submissions').add(data);
    } else {
      await _firestore
          .collection('submissions')
          .doc(existingSubmissionId)
          .update(data);
    }
  }

  Future<void> grade({
    required String submissionId,
    required int score,
    required String feedback,
  }) async {
    await _firestore.collection('submissions').doc(submissionId).update({
      'score': score,
      'feedback': feedback.trim(),
      'status': 'graded',
      'gradedAt': FieldValue.serverTimestamp(),
      'gradedBy': _uid,
    });
  }
}
