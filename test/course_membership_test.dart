import 'package:cic_hub/services/course_membership.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CourseMembership.document', () {
    test('writes the fields the rules and the backfill script agree on', () {
      final doc = CourseMembership.document(
        courseId: '42',
        uid: 'uid-student',
        studentId: 7,
        addedBy: 'uid-admin',
      );

      expect(doc['uid'], 'uid-student');
      expect(doc['courseId'], '42');
      expect(doc['studentId'], '7');
      expect(doc['status'], 'active');
      expect(doc['addedBy'], 'uid-admin');
      expect(doc['addedAt'], isA<FieldValue>());
    });

    test('a student writing their own membership is the one who added it', () {
      final doc = CourseMembership.document(
        courseId: '42',
        uid: 'uid-student',
        studentId: 7,
      );

      expect(doc['addedBy'], 'uid-student');
    });

    test('a completed registration keeps its status', () {
      final doc = CourseMembership.document(
        courseId: '42',
        uid: 'uid-student',
        studentId: 7,
        status: 'completed',
      );

      expect(doc['status'], 'completed');
    });

    test('a missing student id becomes an empty string, not null', () {
      final doc = CourseMembership.document(courseId: '42', uid: 'uid-student');

      expect(doc['studentId'], '');
    });
  });
}
