import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vida_building_app/common/localization/app_localizations.dart';
import 'package:vida_building_app/features/settings/data/service/settings_service.dart';

final localeControllerProvider =
    NotifierProvider<LocaleController, AppLanguage>(LocaleController.new);

class LocaleController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() =>
      ref.read(settingsServiceProvider).loadPreferences().language;

  Future<void> setLanguage(AppLanguage language) async {
    if (state == language) return;
    await ref.read(settingsServiceProvider).saveLanguage(language);
    state = language;
  }
}
