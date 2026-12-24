import 'dart:convert';
import 'dart:io';

import 'package:cic_hub_dashboard/app_theme.dart';
import 'package:cic_hub_dashboard/l10n/l10n.dart';
import 'package:cic_hub_dashboard/settings_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _arb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((String k) => !k.startsWith('@')).toSet();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the dashboard ARB covers the same keys in both languages', () {
    final Set<String> en = _keys(_arb('lib/l10n/app_en.arb'));
    final Set<String> ar = _keys(_arb('lib/l10n/app_ar.arb'));
    expect(ar, en);
    expect(en, isNotEmpty);
  });

  testWidgets('the settings dialog opens in Arabic, right to left', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: Builder(
          builder: (BuildContext context) {
            return Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showDashboardSettings(context),
                  child: const Text('open'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('المظهر'), findsOneWidget);
    final BuildContext dialogContext = tester.element(find.text('الإعدادات'));
    expect(Directionality.of(dialogContext), TextDirection.rtl);
  });

  testWidgets('the dashboard dark theme has a dark background', (
    WidgetTester tester,
  ) async {
    expect(
      AppTheme.dark().scaffoldBackgroundColor.computeLuminance(),
      lessThan(0.2),
    );
    expect(
      AppTheme.light().scaffoldBackgroundColor.computeLuminance(),
      greaterThan(0.8),
    );
  });
}
