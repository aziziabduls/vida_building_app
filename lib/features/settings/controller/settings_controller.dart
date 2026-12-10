import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vida_building_app/common/localization/app_localizations.dart';
import 'package:vida_building_app/common/services/storage_service.dart';

final localeControllerProvider =
    NotifierProvider<LocaleController, AppLanguage>(LocaleController.new);

class LocaleController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    final code = ref.read(authStorageProvider).readLanguageCode();
    return AppLanguage.fromCode(code);
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (state == language) return;
    await ref.read(authStorageProvider).saveLanguageCode(language.code);
    state = language;
  }
}
