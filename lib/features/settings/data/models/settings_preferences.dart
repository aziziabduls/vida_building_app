import 'package:vida_building_app/common/localization/app_localizations.dart';

class SettingsPreferences {
  const SettingsPreferences({
    required this.language,
  });

  final AppLanguage language;

  SettingsPreferences copyWith({AppLanguage? language}) => SettingsPreferences(
    language: language ?? this.language,
  );
}
