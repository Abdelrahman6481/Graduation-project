import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/app_notification.dart';
import 'student_directory.dart';

/// Writes and reads the notification centre.
///
/// Nothing here needs Cloud Functions or FCM: a notification is a document in
/// `notifications/{id}` that the recipient reads, and the app shows the unread
/// count from the same collection. Fan-out to a course or to every student is a
/// batched write done by whoever triggered the event (an instructor publishing
/// results, an admin posting an announcement).
///
/// Firestore rules (see firestore.rules) let staff create a notification for
/// anybody and let the recipient read, mark read and delete their own.
class NotificationService {
  NotificationService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// How many notifications the centre keeps in one page.
  static const int pageSize = 50;

  /// Firestore accepts 500 writes per batch; leave room for the rest of a
  /// transaction-free batch to grow.
  static const int _batchLimit = 400;

  String? get _currentUid => _auth.currentUser?.uid;

  // --- Reading ------------------------------------------------------------

  /// The number shown on the bell.
  Stream<int> unreadCountStream(String uid) {
    if (uid.isEmpty) return Stream<int>.value(0);
    return _firestore
        .collection('notifications')
        .where('recipientUid', isEqualTo: uid)
        .where('read', isEqualTo: false)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          return snapshot.docs.length;
        });
  }

  /// Newest first. Requires the (recipientUid, createdAt) index.
  Stream<List<AppNotification>> streamForUser(
    String uid, {
    int limit = pageSize,
  }) {
    if (uid.isEmpty) return Stream<List<AppNotification>>.value(const []);
    return _firestore
        .collection('notifications')
        .where('recipientUid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) =>
              snapshot.docs.map(AppNotification.fromDoc).toList(),
        );
  }

  Future<void> markRead(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).update({
      'read': true,
      'readAt': FieldValue.serverTimestamp(),
    });
  }

  /// Marks everything the signed-in user has not read yet.
  Future<int> markAllRead(String uid) async {
    if (uid.isEmpty) return 0;
    final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _firestore
            .collection('notifications')
            .where('recipientUid', isEqualTo: uid)
            .where('read', isEqualTo: false)
            .get();

    if (snapshot.docs.isEmpty) return 0;

    int updated = 0;
    for (int start = 0; start < snapshot.docs.length; start += _batchLimit) {
      final int end = min(start + _batchLimit, snapshot.docs.length);
      final WriteBatch batch = _firestore.batch();
      for (final DocumentSnapshot<Map<String, dynamic>> doc
          in snapshot.docs.sublist(start, end)) {
        batch.update(doc.reference, {
          'read': true,
          'readAt': FieldValue.serverTimestamp(),
        });
        updated++;
      }
      await batch.commit();
    }
    return updated;
  }

  Future<void> delete(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).delete();
  }

  // --- Writing ------------------------------------------------------------

  /// Writes one notification per recipient. Returns how many documents were
  /// written. Empty uids are ignored; the same uid is only written once.
  Future<int> send({
    required Iterable<String> recipientUids,
    required AppNotificationType type,
    required String referenceId,
    required String title,
    required String body,
    String? linkKind,
    String? linkId,
  }) async {
    final List<String> recipients =
        recipientUids
            .map((String uid) => uid.trim())
            .where((String uid) => uid.isNotEmpty)
            .toSet()
            .toList();
    if (recipients.isEmpty) return 0;

    final DateTime now = DateTime.now();
    int written = 0;
    for (int start = 0; start < recipients.length; start += _batchLimit) {
      final int end = min(start + _batchLimit, recipients.length);
      final WriteBatch batch = _firestore.batch();
      for (final String uid in recipients.sublist(start, end)) {
        final DocumentReference<Map<String, dynamic>> doc = _firestore
            .collection('notifications')
            .doc(
              AppNotification.documentId(
                type: type,
                referenceId: referenceId,
                recipientUid: uid,
              ),
            );
        final AppNotification notification = AppNotification(
          id: doc.id,
          recipientUid: uid,
          type: type,
          title: title,
          body: body,
          isRead: false,
          createdAt: now,
          linkKind: linkKind,
          linkId: linkId,
        );
        batch.set(doc, notification.toMap());
        written++;
      }
      await batch.commit();
    }
    return written;
  }

  /// Notifies one student that a result is now visible.
  Future<int> notifyResultPublished({
    required String resultId,
    required String? studentUid,
    required String courseName,
    required String courseCode,
    required String letterGrade,
    required num totalGrade,
  }) async {
    final String uid = (studentUid ?? '').trim();
    if (uid.isEmpty) return 0;
    final String course =
        courseCode.isEmpty ? courseName : '$courseCode - $courseName';
    return send(
      recipientUids: [uid],
      type: AppNotificationType.resultPublished,
      referenceId: resultId,
      title: 'Your result is out',
      body: '$course: $letterGrade (${totalGrade.toStringAsFixed(1)})',
      linkKind: 'result',
      linkId: resultId,
    );
  }

  /// Notifies every student that an announcement was posted.
  ///
  /// The recipient list comes from `studentUids`, the id -> uid index the app
  /// already uses, so no extra index is needed. A student with no index entry
  /// (created before the migration) is skipped.
  Future<int> notifyAnnouncement({
    required String announcementId,
    required String title,
    required String category,
    bool urgent = false,
  }) async {
    final List<String> uids = await allStudentUids();
    return send(
      recipientUids: uids,
      type: AppNotificationType.announcement,
      referenceId: announcementId,
      title: title,
      body: urgent
          ? 'Urgent announcement - $category'
          : 'New announcement - $category',
      linkKind: 'announcement',
      linkId: announcementId,
    );
  }

  /// Notifies the students registered in a course that an assignment was
  /// published.
  Future<int> notifyAssignmentCreated({
    required String assignmentId,
    required String courseId,
    required String courseName,
    required String title,
    DateTime? dueAt,
  }) async {
    final List<String> uids = await courseStudentUids(courseId);
    final String due =
        dueAt == null ? '' : ' - due ${DateFormat('d MMM').format(dueAt)}';
    return send(
      recipientUids: uids,
      type: AppNotificationType.assignmentCreated,
      referenceId: assignmentId,
      title: 'New assignment in $courseName',
      body: '$title$due',
      linkKind: 'assignment',
      linkId: assignmentId,
    );
  }

  /// Notifies one student that their submission was graded.
  Future<int> notifyAssignmentGraded({
    required String submissionId,
    required String? studentUid,
    required String assignmentTitle,
    required String courseName,
    required int score,
    required int maxPoints,
  }) async {
    final String uid = (studentUid ?? '').trim();
    if (uid.isEmpty) return 0;
    return send(
      recipientUids: [uid],
      type: AppNotificationType.assignmentGraded,
      referenceId: submissionId,
      title: 'Assignment graded',
      body: '$assignmentTitle ($courseName): $score/$maxPoints',
      linkKind: 'assignment',
      linkId: submissionId,
    );
  }

  // --- Recipient lists ----------------------------------------------------

  /// The uids of the students with an active registration in [courseId].
  Future<List<String>> courseStudentUids(String courseId) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _firestore
            .collection('courseRegistrations')
            .where('courseId', isEqualTo: courseId)
            .where('status', isEqualTo: 'active')
            .get();

    final Set<String> uids = <String>{};
    for (final DocumentSnapshot<Map<String, dynamic>> doc in snapshot.docs) {
      final Map<String, dynamic> data = doc.data() ?? const {};
      final String uid = (data['studentUid'] ?? '').toString();
      if (uid.isNotEmpty) {
        uids.add(uid);
        continue;
      }
      // Registrations written before the migration carry no uid; fall back to
      // the id -> uid index.
      final String? resolved = await StudentDirectory.uidFor(
        data['studentId'] ?? '',
      );
      if (resolved != null && resolved.isNotEmpty) uids.add(resolved);
    }
    return uids.toList();
  }

  /// Every student uid the app knows about, from `studentUids/{studentId}`.
  Future<List<String>> allStudentUids() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
        await _firestore.collection('studentUids').get();
    return snapshot.docs
        .map(
          (DocumentSnapshot<Map<String, dynamic>> doc) =>
              (doc.data()?['uid'] ?? '').toString(),
        )
        .where((String uid) => uid.isNotEmpty)
        .toSet()
        .toList();
  }

  /// Best-effort wrapper for hooks: a notification must never break the action
  /// that triggered it (publishing a result, posting an announcement).
  Future<void> quietly(Future<int> Function() work) async {
    try {
      await work();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Notification was not written: $e');
      }
    }
  }

  /// The signed-in user's uid, for screens that only need to show their own
  /// list.
  String get currentUidOrEmpty => _currentUid ?? '';
}
