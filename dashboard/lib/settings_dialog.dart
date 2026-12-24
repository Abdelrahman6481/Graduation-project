import 'package:flutter/material.dart';

import 'app_settings.dart';
import 'l10n/l10n.dart';

/// Language and appearance for the dashboard. Same two choices as the phone
/// app, and the same stored keys, so a member of staff who picked Arabic on
/// their phone finds the dashboard in Arabic too.
Future<void> showDashboardSettings(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: Text(dialogContext.l10n.settings),
        content: SizedBox(
          width: 380,
          child: ListenableBuilder(
            listenable: AppSettings.instance,
            builder: (BuildContext context, Widget? _) {
              final AppSettings settings = AppSettings.instance;
              final String language =
                  settings.locale?.languageCode ?? 'system';
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Heading(text: context.l10n.language),
                  _Choice(
                    label: context.l10n.languageSystem,
                    selected: language == 'system',
                    onTap: () => settings.setLocale(null),
                  ),
                  _Choice(
                    label: context.l10n.languageArabic,
                    selected: language == 'ar',
                    onTap: () => settings.setLocale(const Locale('ar')),
                  ),
                  _Choice(
                    label: context.l10n.languageEnglish,
                    selected: language == 'en',
                    onTap: () => settings.setLocale(const Locale('en')),
                  ),
                  const SizedBox(height: 12),
                  _Heading(text: context.l10n.appearance),
                  _Choice(
                    label: context.l10n.themeSystem,
                    selected: settings.themeMode == ThemeMode.system,
                    onTap: () => settings.setThemeMode(ThemeMode.system),
                  ),
                  _Choice(
                    label: context.l10n.themeLight,
                    selected: settings.themeMode == ThemeMode.light,
                    onTap: () => settings.setThemeMode(ThemeMode.light),
                  ),
                  _Choice(
                    label: context.l10n.themeDark,
                    selected: settings.themeMode == ThemeMode.dark,
                    onTap: () => settings.setThemeMode(ThemeMode.dark),
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogContext.l10n.close),
          ),
        ],
      );
    },
  );
}

class _Heading extends StatelessWidget {
  const _Heading({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Icon(
        selected ? Icons.check_circle_rounded : Icons.circle_outlined,
        color: selected ? scheme.primary : scheme.outlineVariant,
        size: 20,
      ),
      onTap: onTap,
    );
  }
}
