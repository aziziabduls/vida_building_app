import 'package:material_ui/material_ui.dart';
import 'package:vida_building_app/common/localization/app_localizations.dart';

class SettingsLanguageTile extends StatelessWidget {
  const SettingsLanguageTile({
    super.key,
    required this.currentLanguage,
    required this.enabled,
    required this.onTap,
  });

  final AppLanguage currentLanguage;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            l10n.preferencesSection,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.language_outlined),
          title: Text(l10n.languageTitle),
          subtitle: Text(currentLanguage.nativeName),
          trailing: const Icon(Icons.chevron_right),
          onTap: enabled ? onTap : null,
        ),
        const Divider(),
      ],
    );
  }
}
