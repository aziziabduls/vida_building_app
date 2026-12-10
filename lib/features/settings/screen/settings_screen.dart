import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vida_building_app/common/localization/app_localizations.dart';
import 'package:vida_building_app/common/models/app_exception.dart';
import 'package:vida_building_app/common/models/auth_session.dart';
import 'package:vida_building_app/features/auth/controller/auth_controller.dart';
import 'package:vida_building_app/features/settings/controller/settings_controller.dart';
import 'package:vida_building_app/features/settings/widget/language_picker_sheet.dart';
import 'package:vida_building_app/features/settings/widget/logout_confirm_dialog.dart';
import 'package:vida_building_app/features/settings/widget/settings_account_section.dart';
import 'package:vida_building_app/features/settings/widget/settings_language_tile.dart';
import 'package:vida_building_app/features/settings/widget/settings_logout_button.dart';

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
    final isLoggingOut = ref.watch(
      logoutControllerProvider.select((state) => state.isLoading),
    );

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
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (session != null) SettingsAccountSection(user: session.user),
          SettingsLanguageTile(
            currentLanguage: currentLanguage,
            enabled: !isLoggingOut,
            onTap: () => _showLanguagePicker(context, ref, currentLanguage),
          ),
          SettingsLogoutButton(
            isLoading: isLoggingOut,
            onPressed: () => _confirmLogout(context, ref),
          ),
        ],
      ),
    );
  }
}
