/// Where a student stands on one assignment, worked out from their submission.
///
/// Kept as plain functions so the assignment list and the tests agree on the
/// same rules: a submission with a score is graded, a submission without one is
/// waiting for a grade, and no submission means nothing handed in yet.
enum SubmissionState { notSubmitted, submitted, graded }

SubmissionState submissionStateOf(Map<String, dynamic>? submission) {
  if (submission == null) return SubmissionState.notSubmitted;
  if (submission['score'] != null) return SubmissionState.graded;
  return SubmissionState.submitted;
}

/// The short label the assignment card shows.
String submissionStateLabel(
  Map<String, dynamic>? submission, {
  int? maxPoints,
}) {
  switch (submissionStateOf(submission)) {
    case SubmissionState.notSubmitted:
      return 'Not submitted';
    case SubmissionState.submitted:
      return 'Submitted';
    case SubmissionState.graded:
      final Object? score = submission?['score'];
      if (maxPoints == null) return 'Graded $score';
      return 'Graded $score/$maxPoints';
  }
}
