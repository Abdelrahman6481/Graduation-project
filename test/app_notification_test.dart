import 'package:cic_hub/models/app_notification.dart';
import 'package:cic_hub/pages/notifications_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppNotificationType', () {
    test('wire values are the ones Firestore stores', () {
      expect(AppNotificationType.resultPublished.wire, 'result_published');
      expect(AppNotificationType.announcement.wire, 'announcement');
      expect(AppNotificationType.assignmentCreated.wire, 'assignment_created');
      expect(AppNotificationType.assignmentGraded.wire, 'assignment_graded');
    });

    test('fromWire reads the stored value back', () {
      expect(
        AppNotificationType.fromWire('assignment_graded'),
        AppNotificationType.assignmentGraded,
      );
      expect(AppNotificationType.fromWire('nonsense'), isNull);
    });
  });

  group('AppNotification', () {
    test('document id is stable for the same event and recipient', () {
      final String first = AppNotification.documentId(
        type: AppNotificationType.resultPublished,
        referenceId: '12_7',
        recipientUid: 'uid-1',
      );
      final String second = AppNotification.documentId(
        type: AppNotificationType.resultPublished,
        referenceId: '12_7',
        recipientUid: 'uid-1',
      );

      expect(first, second);
      expect(first, 'result_published_12_7_uid-1');
    });

    test('document id differs per recipient and sanitises slashes', () {
      expect(
        AppNotification.documentId(
          type: AppNotificationType.announcement,
          referenceId: 'abc',
          recipientUid: 'uid-1',
        ),
        isNot(
          AppNotification.documentId(
            type: AppNotificationType.announcement,
            referenceId: 'abc',
            recipientUid: 'uid-2',
          ),
        ),
      );
      expect(
        AppNotification.documentId(
          type: AppNotificationType.assignmentCreated,
          referenceId: 'courses/7/assignments/3',
          recipientUid: 'uid-1',
        ),
        'assignment_created_courses_7_assignments_3_uid-1',
      );
    });

    test('toMap carries every field the rules and the list need', () {
      final AppNotification notification = AppNotification(
        id: 'n1',
        recipientUid: 'uid-1',
        type: AppNotificationType.assignmentGraded,
        title: 'Assignment graded',
        body: 'Essay 1 (Math): 8/10',
        isRead: false,
        linkKind: 'assignment',
        linkId: 'sub-9',
      );

      final Map<String, dynamic> map = notification.toMap();

      expect(map['recipientUid'], 'uid-1');
      expect(map['type'], 'assignment_graded');
      expect(map['title'], 'Assignment graded');
      expect(map['body'], 'Essay 1 (Math): 8/10');
      expect(map['read'], isFalse);
      expect(map['linkKind'], 'assignment');
      expect(map['linkId'], 'sub-9');
      expect(map['createdAt'], isA<FieldValue>());
    });

    test('fromMap reads a Firestore document, timestamps included', () {
      final DateTime created = DateTime.utc(2026, 12, 24, 9, 30);
      final AppNotification notification = AppNotification.fromMap('n1', {
        'recipientUid': 'uid-1',
        'type': 'result_published',
        'title': 'Your result is out',
        'body': 'CS101 - Intro: A (91.0)',
        'read': true,
        'createdAt': Timestamp.fromDate(created),
      });

      expect(notification.id, 'n1');
      expect(notification.type, AppNotificationType.resultPublished);
      expect(notification.isRead, isTrue);
      expect(notification.createdAt, isNotNull);
      expect(
        notification.createdAt!.isAtSameMomentAs(created),
        isTrue,
      );
      expect(notification.linkKind, isNull);
    });

    test('fromMap tolerates a missing or unknown type', () {
      final AppNotification notification = AppNotification.fromMap('n2', {
        'recipientUid': 'uid-1',
        'type': 'something_new',
        'read': false,
      });

      expect(notification.type, AppNotificationType.announcement);
      expect(notification.createdAt, isNull);
    });

    test('copyWith only changes what it is given', () {
      final AppNotification notification = AppNotification(
        id: 'n1',
        recipientUid: 'uid-1',
        type: AppNotificationType.announcement,
        title: 'Exam schedule',
        body: 'New announcement - Exams',
        isRead: false,
      );

      final AppNotification read = notification.copyWith(isRead: true);

      expect(read.isRead, isTrue);
      expect(read.title, 'Exam schedule');
      expect(read.id, 'n1');
    });
  });

  group('formatNotificationTime', () {
    final DateTime now = DateTime(2026, 12, 24, 12, 0);

    test('reads naturally for recent times', () {
      expect(
        formatNotificationTime(now.subtract(const Duration(seconds: 20)), now: now),
        'just now',
      );
      expect(
        formatNotificationTime(now.subtract(const Duration(minutes: 12)), now: now),
        '12 min ago',
      );
      expect(
        formatNotificationTime(now.subtract(const Duration(hours: 3)), now: now),
        '3 h ago',
      );
      expect(
        formatNotificationTime(now.subtract(const Duration(days: 1)), now: now),
        'yesterday',
      );
    });

    test('falls back to a date after a week', () {
      expect(
        formatNotificationTime(DateTime(2026, 12, 1, 8), now: now),
        '01/12/2026',
      );
      expect(formatNotificationTime(null), '');
    });
  });
}
