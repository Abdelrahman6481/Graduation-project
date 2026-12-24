// Validation for the exam schedule form, kept out of the widget so the rules
// can be tested without building a page.

final RegExp _datePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
final RegExp _timePattern = RegExp(r'^(\d{1,2}):(\d{2})$');

const String _dateMessage = 'Date must look like 2026-05-14.';
const String _timeMessage = 'Time must look like 09:30.';

/// Null when the form can be saved, otherwise the message to show.
///
/// The app stores the date as 'YYYY-MM-DD' and the time as 'HH:MM' strings and
/// sorts the timetable by the date string, so both are checked before anything
/// is written. The date also has to be a real day: DateTime happily rolls
/// 2026-02-31 over into March, which would put the exam on the wrong day.
String? validateExamForm({
  required String courseId,
  required String date,
  required String time,
}) {
  if (courseId.isEmpty) return 'Pick a course.';

  final RegExpMatch? dateMatch = _datePattern.firstMatch(date);
  if (dateMatch == null) return _dateMessage;

  final int year = int.parse(dateMatch.group(1)!);
  final int month = int.parse(dateMatch.group(2)!);
  final int day = int.parse(dateMatch.group(3)!);
  final DateTime parsed = DateTime(year, month, day);
  if (parsed.year != year || parsed.month != month || parsed.day != day) {
    return _dateMessage;
  }

  final RegExpMatch? timeMatch = _timePattern.firstMatch(time);
  if (timeMatch == null) return _timeMessage;

  final int hour = int.parse(timeMatch.group(1)!);
  final int minute = int.parse(timeMatch.group(2)!);
  if (hour > 23 || minute > 59) return _timeMessage;

  return null;
}
