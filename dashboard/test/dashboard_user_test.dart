import 'package:cic_hub_dashboard/dashboard_user.dart';
import 'package:flutter_test/flutter_test.dart';

DashboardUser userWith(String role) => DashboardUser(
  uid: 'uid-1',
  role: role,
  profileId: '5',
  name: 'Test',
  email: 'test@example.com',
);

void main() {
  group('DashboardUser role helpers', () {
    test('admin', () {
      final user = userWith('admin');
      expect(user.isAdmin, isTrue);
      expect(user.isInstructor, isFalse);
      expect(user.isStudent, isFalse);
    });

    test('instructor', () {
      final user = userWith('instructor');
      expect(user.isAdmin, isFalse);
      expect(user.isInstructor, isTrue);
      expect(user.isStudent, isFalse);
    });

    test('student', () {
      final user = userWith('student');
      expect(user.isAdmin, isFalse);
      expect(user.isInstructor, isFalse);
      expect(user.isStudent, isTrue);
    });

    test('an unknown role matches nothing', () {
      final user = userWith('');
      expect(user.isAdmin, isFalse);
      expect(user.isInstructor, isFalse);
      expect(user.isStudent, isFalse);
    });
  });
}
