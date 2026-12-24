import 'package:cic_hub_dashboard/dashboard_user.dart';
import 'package:cic_hub_dashboard/pages/import_students_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The import page lays itself out at a laptop width without overflowing, and
/// refuses to run before a file is read. The parsing and validation rules are
/// covered by student_import_test.dart.
void main() {
  const DashboardUser admin = DashboardUser(
    uid: 'uid-admin',
    role: 'admin',
    profileId: '1',
    name: 'Admin',
    email: 'admin@example.com',
  );

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ImportStudentsPage(user: admin))),
    );
    await tester.pump();
  }

  testWidgets('shows the upload controls and the expected columns', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Import students'), findsOneWidget);
    expect(find.text('Choose file'), findsOneWidget);
    expect(find.text('Pick a file to see the preview.'), findsOneWidget);
    expect(find.textContaining('collegeName'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing can be created before a file is read', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    expect(find.textContaining('Create '), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
