import 'package:material_ui/material_ui.dart';
import 'package:vida_building_app/common/localization/app_localizations.dart';

class LanguagePickerSheet extends StatelessWidget {
  const LanguagePickerSheet({
    super.key,
    required this.currentLanguage,
    required this.onSelected,
  });

  final AppLanguage currentLanguage;
  final ValueChanged<AppLanguage> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
            child: Text(
              l10n.selectLanguageTitle,
              style: theme.textTheme.titleMedium,
            ),
          ),
          for (final language in AppLanguage.values)
            ListTile(
              title: Text(language.nativeName),
              trailing: language == currentLanguage
                  ? Icon(Icons.check, color: theme.colorScheme.primary)
                  : null,
              onTap: () {
                onSelected(language);
                Navigator.of(context).pop();
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
