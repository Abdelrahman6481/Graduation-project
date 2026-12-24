import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Writes notification-centre entries from the dashboard.
///
/// The mobile app has the same writer in `lib/services/notification_service.dart`;
/// the two packages cannot share code, so the document shape is repeated here
/// and must stay identical:
///
///     notifications/{type}_{referenceId}_{recipientUid}
///       recipientUid, type, title, body, read, createdAt, linkKind, linkId
///
/// Nothing here needs Cloud Functions or FCM. A failure never breaks the action
/// that triggered it - every hook goes through [quietly].
class DashboardNotifications {
  DashboardNotifications({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  static const int _batchLimit = 400;

  /// Notifies every student that an announcement was posted.
  Future<int> notifyAnnouncement({
    required String announcementId,
    required String title,
    required String category,
    bool urgent = false,
  }) async {
    final List<String> uids = await _allStudentUids();
    return _send(
      recipientUids: uids,
      type: 'announcement',
      referenceId: announcementId,
      title: title,
      body: urgent
          ? 'Urgent announcement - $category'
          : 'New announcement - $category',
      linkKind: 'announcement',
      linkId: announcementId,
    );
  }

  /// Notifies one student that a result is now visible.
  Future<int> notifyResultPublished({
    required String resultId,
    required String? studentUid,
    required String courseCode,
    required String courseName,
    required String letterGrade,
    required num totalGrade,
  }) async {
    final String uid = (studentUid ?? '').trim();
    if (uid.isEmpty) return 0;
    final String course =
        courseCode.isEmpty ? courseName : '$courseCode - $courseName';
    return _send(
      recipientUids: <String>[uid],
      type: 'result_published',
      referenceId: resultId,
      title: 'Your result is out',
      body: '$course: $letterGrade (${totalGrade.toStringAsFixed(1)})',
      linkKind: 'result',
      linkId: resultId,
    );
  }

  /// The uid that owns a numeric student id, from `studentUids/{id}`. Used for
  /// result documents written before the migration, which carry no uid.
  Future<String?> uidForStudentId(String studentId) async {
    final String id = studentId.trim();
    if (id.isEmpty) return null;
    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _firestore.collection('studentUids').doc(id).get();
    final String uid = (doc.data()?['uid'] ?? '').toString();
    return uid.isEmpty ? null : uid;
  }

  /// Best-effort wrapper: the publish or the announcement already happened.
  Future<void> quietly(Future<int> Function() work) async {
    try {
      await work();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Notification was not written: $e');
      }
    }
  }

  Future<List<String>> _allStudentUids() async {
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

  Future<int> _send({
    required Iterable<String> recipientUids,
    required String type,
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

    int written = 0;
    for (int start = 0; start < recipients.length; start += _batchLimit) {
      final int end =
          (start + _batchLimit) > recipients.length
              ? recipients.length
              : start + _batchLimit;
      final WriteBatch batch = _firestore.batch();
      for (final String uid in recipients.sublist(start, end)) {
        final DocumentReference<Map<String, dynamic>> doc = _firestore
            .collection('notifications')
            .doc(
              '${type}_${referenceId.replaceAll('/', '_')}_$uid',
            );
        batch.set(doc, {
          'recipientUid': uid,
          'type': type,
          'title': title,
          'body': body,
          'read': false,
          'createdAt': FieldValue.serverTimestamp(),
          if (linkKind != null) 'linkKind': linkKind,
          if (linkId != null) 'linkId': linkId,
        });
        written++;
      }
      await batch.commit();
    }
    return written;
  }
}
