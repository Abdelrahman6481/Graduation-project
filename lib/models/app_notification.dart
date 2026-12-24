import 'package:cloud_firestore/cloud_firestore.dart';

/// What a notification is about. The wire value is what Firestore stores, so it
/// stays stable even if the enum is renamed.
enum AppNotificationType {
  resultPublished('result_published'),
  announcement('announcement'),
  assignmentCreated('assignment_created'),
  assignmentGraded('assignment_graded');

  const AppNotificationType(this.wire);

  final String wire;

  static AppNotificationType? fromWire(String value) {
    for (final AppNotificationType type in AppNotificationType.values) {
      if (type.wire == value) return type;
    }
    return null;
  }
}

/// One entry in a user's notification centre.
///
/// Stored in `notifications/{notificationId}`:
///
///     recipientUid  string   the Firebase Auth uid that sees it
///     type          string   one of [AppNotificationType.wire]
///     title         string   list heading
///     body          string   one-line detail
///     read          bool     false until the recipient opens it
///     createdAt     timestamp
///     linkKind      string?  'course' | 'assignment' | 'announcement' | 'result'
///     linkId        string?  id of the thing the notification is about
///
/// The document id is derived from the event ([documentId]) so the same event
/// can never produce two notifications for the same person.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.recipientUid,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    this.createdAt,
    this.linkKind,
    this.linkId,
  });

  final String id;
  final String recipientUid;
  final AppNotificationType type;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? createdAt;
  final String? linkKind;
  final String? linkId;

  /// Stable id for one event and one recipient.
  ///
  /// The reference is sanitised because Firestore document ids cannot contain a
  /// slash. A re-published result therefore updates the same notification
  /// instead of adding a second one.
  static String documentId({
    required AppNotificationType type,
    required String referenceId,
    required String recipientUid,
  }) {
    final String reference =
        referenceId.trim().replaceAll('/', '_').replaceAll('\\', '_');
    return '${type.wire}_${reference}_${recipientUid.trim()}';
  }

  /// The document body written to Firestore. `createdAt` is a server timestamp
  /// so the order of the list does not depend on the device clock.
  Map<String, dynamic> toMap() {
    return {
      'recipientUid': recipientUid,
      'type': type.wire,
      'title': title,
      'body': body,
      'read': isRead,
      'createdAt': FieldValue.serverTimestamp(),
      if (linkKind != null) 'linkKind': linkKind,
      if (linkId != null) 'linkId': linkId,
    };
  }

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    return AppNotification(
      id: id,
      recipientUid: (map['recipientUid'] ?? '').toString(),
      type:
          AppNotificationType.fromWire((map['type'] ?? '').toString()) ??
          AppNotificationType.announcement,
      title: (map['title'] ?? '').toString(),
      body: (map['body'] ?? '').toString(),
      isRead: map['read'] == true,
      createdAt: _parseTimestamp(map['createdAt']),
      linkKind: map['linkKind']?.toString(),
      linkId: map['linkId']?.toString(),
    );
  }

  factory AppNotification.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return AppNotification.fromMap(doc.id, doc.data() ?? const {});
  }

  AppNotification copyWith({bool? isRead, DateTime? createdAt}) {
    return AppNotification(
      id: id,
      recipientUid: recipientUid,
      type: type,
      title: title,
      body: body,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      linkKind: linkKind,
      linkId: linkId,
    );
  }

  static DateTime? _parseTimestamp(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
