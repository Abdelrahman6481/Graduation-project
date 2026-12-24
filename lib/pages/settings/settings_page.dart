import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../services/app_settings.dart';

/// Language and appearance. Both default to the phone's own settings; picking
/// one here overrides it for this app only.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListenableBuilder(
        listenable: AppSettings.instance,
        builder: (BuildContext context, Widget? _) {
          final AppSettings settings = AppSettings.instance;
          final String language = settings.locale?.languageCode ?? 'system';
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              _SectionTitle(title: l10n.language),
              _ChoiceTile(
                title: l10n.languageSystem,
                selected: language == 'system',
                onTap: () => settings.setLocale(null),
              ),
              _ChoiceTile(
                title: l10n.languageArabic,
                selected: language == 'ar',
                onTap: () => settings.setLocale(const Locale('ar')),
              ),
              _ChoiceTile(
                title: l10n.languageEnglish,
                selected: language == 'en',
                onTap: () => settings.setLocale(const Locale('en')),
              ),
              const Divider(height: 24),
              _SectionTitle(title: l10n.appearance),
              _ChoiceTile(
                title: l10n.themeSystem,
                selected: settings.themeMode == ThemeMode.system,
                onTap: () => settings.setThemeMode(ThemeMode.system),
              ),
              _ChoiceTile(
                title: l10n.themeLight,
                selected: settings.themeMode == ThemeMode.light,
                onTap: () => settings.setThemeMode(ThemeMode.light),
              ),
              _ChoiceTile(
                title: l10n.themeDark,
                selected: settings.themeMode == ThemeMode.dark,
                onTap: () => settings.setThemeMode(ThemeMode.dark),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return ListTile(
      title: Text(title),
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: scheme.primary)
          : Icon(Icons.circle_outlined, color: scheme.outlineVariant),
      onTap: onTap,
    );
  }
}
