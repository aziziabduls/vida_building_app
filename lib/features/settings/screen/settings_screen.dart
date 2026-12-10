import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vida_building_app/common/localization/app_localizations.dart';
import 'package:vida_building_app/common/models/app_exception.dart';
import 'package:vida_building_app/common/models/auth_session.dart';
import 'package:vida_building_app/features/auth/controller/auth_controller.dart';
import 'package:vida_building_app/features/settings/controller/settings_controller.dart';
import 'package:vida_building_app/features/settings/widget/language_picker_sheet.dart';
import 'package:vida_building_app/features/settings/widget/logout_confirm_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _showLanguagePicker(
    BuildContext context,
    WidgetRef ref,
    AppLanguage currentLanguage,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => LanguagePickerSheet(
      currentLanguage: currentLanguage,
      onSelected: (language) =>
          ref.read(localeControllerProvider.notifier).setLanguage(language),
    ),
  );

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const LogoutConfirmDialog(),
    );

    if (confirmed == true) {
      await ref.read(logoutControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authControllerProvider);
    final currentLanguage = ref.watch(localeControllerProvider);
    final logoutState = ref.watch(logoutControllerProvider);
    final isLoggingOut = logoutState.isLoading;
    final theme = Theme.of(context);

    ref.listen<AuthSession?>(authControllerProvider, (_, next) {
      if (next == null && context.mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });

    ref.listen<AsyncValue<void>>(logoutControllerProvider, (_, next) {
      next.whenOrNull(
        error: (error, _) {
          final message =
              error is AppException ? error.message : l10n.unexpectedError;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (session != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                l10n.accountSection,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            ListTile(
              leading: CircleAvatar(
                child: Text(
                  session.user.fullName.isNotEmpty
                      ? session.user.fullName[0].toUpperCase()
                      : '?',
                ),
              ),
              title: Text(session.user.fullName),
              subtitle: Text(session.user.email),
            ),
            const Divider(),
          ],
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
            onTap: isLoggingOut
                ? null
                : () => _showLanguagePicker(context, ref, currentLanguage),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.tonalIcon(
              onPressed: isLoggingOut
                  ? null
                  : () => _confirmLogout(context, ref),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                backgroundColor: theme.colorScheme.errorContainer,
                foregroundColor: theme.colorScheme.onErrorContainer,
              ),
              icon: isLoggingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout),
              label: Text(l10n.logoutButton),
            ),
          ),
        ],
      ),
    );
  }
}
