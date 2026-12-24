import 'package:cic_hub_dashboard/exam_schedule_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateExamForm', () {
    test('accepts a complete exam', () {
      expect(
        validateExamForm(courseId: '3', date: '2026-05-14', time: '09:30'),
        isNull,
      );
    });

    test('accepts a one digit hour, like the app writes it', () {
      expect(
        validateExamForm(courseId: '3', date: '2026-05-14', time: '9:30'),
        isNull,
      );
    });

    test('asks for a course first', () {
      expect(
        validateExamForm(courseId: '', date: '2026-05-14', time: '09:30'),
        'Pick a course.',
      );
    });

    test('rejects a date the timetable cannot sort', () {
      expect(
        validateExamForm(courseId: '3', date: '14/05/2026', time: '09:30'),
        'Date must look like 2026-05-14.',
      );
      expect(
        validateExamForm(courseId: '3', date: '2026-13-45', time: '09:30'),
        'Date must look like 2026-05-14.',
      );
      expect(
        validateExamForm(courseId: '3', date: '', time: '09:30'),
        'Date must look like 2026-05-14.',
      );
    });

    test('rejects a time without minutes', () {
      expect(
        validateExamForm(courseId: '3', date: '2026-05-14', time: '9'),
        'Time must look like 09:30.',
      );
      expect(
        validateExamForm(courseId: '3', date: '2026-05-14', time: ''),
        'Time must look like 09:30.',
      );
    });
  });
}
