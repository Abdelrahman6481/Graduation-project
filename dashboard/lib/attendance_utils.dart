// Helpers the dashboard attendance screen shares with its tests.

/// The document id the mobile app writes for one attendance record:
///
///   '{studentId}_{courseId}_{year}-{month}-{day}'
///
/// The month and the day are not zero padded (the app builds them from
/// `date.month` and `date.day`), so the dashboard has to build the same string.
/// A padded id would create a second record for the same student, course and
/// day, and the two screens would disagree about who was present.
String attendanceDocId({
  required int studentId,
  required int courseId,
  required DateTime date,
}) {
  return '${studentId}_${courseId}_${date.year}-${date.month}-${date.day}';
}

/// 'present' / 'absent' / 'not marked' for the roster summary.
String attendanceLabel(bool? isPresent) {
  if (isPresent == null) return 'not marked';
  return isPresent ? 'present' : 'absent';
}
