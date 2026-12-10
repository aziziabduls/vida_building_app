import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vida_building_app/common/localization/app_localizations.dart';
import 'package:vida_building_app/common/services/storage_service.dart';
import 'package:vida_building_app/features/settings/data/models/settings_preferences.dart';

final settingsServiceProvider = Provider<SettingsService>(
  (ref) => SettingsService(ref.watch(sharedPreferencesProvider)),
);

class SettingsService {
  SettingsService(this._prefs);

  static const _languageKey = 'app_language';

  final SharedPreferences _prefs;

  SettingsPreferences loadPreferences() {
    final code = _prefs.getString(_languageKey);
    return SettingsPreferences(language: AppLanguage.fromCode(code));
  }

  Future<void> saveLanguage(AppLanguage language) async {
    await _prefs.setString(_languageKey, language.code);
  }
}
