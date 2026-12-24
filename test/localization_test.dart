import 'dart:convert';
import 'dart:io';

import 'package:cic_hub/l10n/l10n.dart';
import 'package:cic_hub/pages/settings/settings_page.dart';
import 'package:cic_hub/services/app_settings.dart';
import 'package:cic_hub/services/auth_service.dart';
import 'package:cic_hub/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> _arb(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((String k) => !k.startsWith('@')).toSet();

/// A MaterialApp wired exactly like main.dart, so the tests exercise the real
/// delegates and themes rather than a simplified copy.
Widget _app({
  Locale? locale,
  ThemeMode themeMode = ThemeMode.system,
  Widget? home,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: themeMode,
    home: home ?? const SettingsPage(),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ARB files', () {
    final Map<String, dynamic> en = _arb('lib/l10n/app_en.arb');
    final Map<String, dynamic> ar = _arb('lib/l10n/app_ar.arb');

    test('Arabic covers every English key', () {
      expect(_keys(ar), _keys(en));
    });

    test('no string is empty', () {
      for (final String key in _keys(en)) {
        expect((en[key] as String).trim(), isNotEmpty, reason: 'en/$key');
        expect((ar[key] as String).trim(), isNotEmpty, reason: 'ar/$key');
      }
    });

    test('the interface really is translated, not copied', () {
      // Language names are written in their own language in both files, and
      // brand names do not translate.
      const Set<String> exempt = <String>{
        'languageArabic',
        'languageEnglish',
      };
      final List<String> untranslated = <String>[];
      for (final String key in _keys(en)) {
        final String english = en[key] as String;
        final String arabic = ar[key] as String;
        if (exempt.contains(key)) continue;
        if (english == arabic && !english.contains('CIC')) {
          untranslated.add(key);
        }
      }
      expect(untranslated, isEmpty);
    });

    test('Arabic strings carry Arabic letters', () {
      final RegExp arabic = RegExp(r'[\u0600-\u06FF]');
      for (final String key in _keys(ar)) {
        if (key == 'languageEnglish') continue;
        expect(arabic.hasMatch(ar[key] as String), isTrue, reason: 'ar/$key');
      }
    });
  });

  group('language', () {
    testWidgets('Arabic renders right to left', (WidgetTester tester) async {
      await tester.pumpWidget(_app(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(SettingsPage));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(find.text('الإعدادات'), findsOneWidget);
    });

    testWidgets('English renders left to right', (WidgetTester tester) async {
      await tester.pumpWidget(_app(locale: const Locale('en')));
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(SettingsPage));
      expect(Directionality.of(context), TextDirection.ltr);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('the choice is saved and read back', (
      WidgetTester tester,
    ) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await AppSettings.instance.setLocale(const Locale('ar'));
      await AppSettings.instance.setThemeMode(ThemeMode.dark);
      expect(AppSettings.instance.locale?.languageCode, 'ar');
      expect(AppSettings.instance.themeMode, ThemeMode.dark);

      await AppSettings.instance.setLocale(null);
      await AppSettings.instance.setThemeMode(ThemeMode.system);
      expect(AppSettings.instance.locale, isNull);
      expect(AppSettings.instance.themeMode, ThemeMode.system);
    });
  });

  group('appearance', () {
    testWidgets('dark mode paints a dark background', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(themeMode: ThemeMode.dark));
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(SettingsPage));
      final Color background = Theme.of(context).scaffoldBackgroundColor;
      expect(background.computeLuminance(), lessThan(0.2));
    });

    testWidgets('light mode paints a light background', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_app(themeMode: ThemeMode.light));
      await tester.pumpAndSettle();

      final BuildContext context = tester.element(find.byType(SettingsPage));
      final Color background = Theme.of(context).scaffoldBackgroundColor;
      expect(background.computeLuminance(), greaterThan(0.8));
    });

    test('the app bar keeps a readable brand colour in both themes', () {
      expect(AppTheme.light().appBarTheme.backgroundColor, AppTheme.brand);
      expect(
        AppTheme.dark().appBarTheme.backgroundColor,
        isNot(AppTheme.brand),
      );
      expect(AppTheme.dark().appBarTheme.foregroundColor, isNotNull);
    });
  });

  group('sign-in errors', () {
    test('are shown in the language the app is running in', () async {
      final AppLocalizations arabic = await AppLocalizations.delegate.load(
        const Locale('ar'),
      );
      const AuthResult banned = AuthResult(
        success: false,
        code: 'banned',
        message: 'Your account has been banned. Please contact admin.',
      );
      expect(banned.localizedMessage(arabic), contains('اتحظر'));
      expect(banned.localizedMessage(arabic), isNot(banned.message));
    });
  });
}
