import 'package:cic_hub/models/submission_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('submissionStateOf', () {
    test('nothing handed in', () {
      expect(submissionStateOf(null), SubmissionState.notSubmitted);
    });

    test('handed in but not graded', () {
      expect(
        submissionStateOf({'id': 's1', 'text': 'my answer'}),
        SubmissionState.submitted,
      );
    });

    test('graded once a score is there', () {
      expect(
        submissionStateOf({'id': 's1', 'text': 'my answer', 'score': 8}),
        SubmissionState.graded,
      );
      expect(
        submissionStateOf({'id': 's1', 'score': 0}),
        SubmissionState.graded,
      );
    });
  });

  group('submissionStateLabel', () {
    test('labels each state', () {
      expect(submissionStateLabel(null), 'Not submitted');
      expect(submissionStateLabel({'id': 's1'}), 'Submitted');
      expect(
        submissionStateLabel({'id': 's1', 'score': 8}, maxPoints: 10),
        'Graded 8/10',
      );
    });

    test('falls back when the assignment has no points', () {
      expect(submissionStateLabel({'id': 's1', 'score': 8}), 'Graded 8');
    });
  });
}
