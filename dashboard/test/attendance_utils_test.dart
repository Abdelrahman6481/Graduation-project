import 'package:cic_hub_dashboard/attendance_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('attendanceDocId', () {
    test('matches the id the mobile app writes', () {
      expect(
        attendanceDocId(
          studentId: 12,
          courseId: 3,
          date: DateTime(2026, 5, 14),
        ),
        '12_3_2026-5-14',
      );
    });

    test('does not zero pad the month or the day', () {
      // The app builds the id from date.month / date.day, so padding here
      // would create a second record for the same student, course and day.
      expect(
        attendanceDocId(
          studentId: 7,
          courseId: 2,
          date: DateTime(2026, 1, 5),
        ),
        '7_2_2026-1-5',
      );
    });

    test('ignores the time of day', () {
      expect(
        attendanceDocId(
          studentId: 7,
          courseId: 2,
          date: DateTime(2026, 1, 5, 23, 59),
        ),
        attendanceDocId(
          studentId: 7,
          courseId: 2,
          date: DateTime(2026, 1, 5, 8, 15),
        ),
      );
    });
  });

  group('attendanceLabel', () {
    test('says not marked when there is no record', () {
      expect(attendanceLabel(null), 'not marked');
    });

    test('says present or absent from the record', () {
      expect(attendanceLabel(true), 'present');
      expect(attendanceLabel(false), 'absent');
    });
  });
}
