import 'package:material_ui/material_ui.dart';

/// Daftar bahasa yang didukung aplikasi.
/// Untuk menambah bahasa baru, tambahkan entri di enum ini dan
/// lengkapi terjemahannya pada [AppLocalizations._localizedValues].
enum AppLanguage {
  indonesian(
    code: 'id',
    locale: Locale('id'),
    nativeName: 'Bahasa Indonesia',
  ),
  english(
    code: 'en',
    locale: Locale('en'),
    nativeName: 'English',
  );

  const AppLanguage({
    required this.code,
    required this.locale,
    required this.nativeName,
  });

  final String code;
  final Locale locale;
  final String nativeName;

  static AppLanguage fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return AppLanguage.indonesian;
  }
}

class AppLocalizations {
  const AppLocalizations(this.language);

  final AppLanguage language;

  static List<Locale> get supportedLocales =>
      AppLanguage.values.map((e) => e.locale).toList(growable: false);

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(AppLanguage.indonesian);
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'id': {
      'homeTitle': 'Beranda',
      'recommendedForYou': 'Rekomendasi untuk kamu',
      'noRecommendations': 'Belum ada rekomendasi',
      'settingsTitle': 'Pengaturan',
      'accountSection': 'Akun',
      'preferencesSection': 'Preferensi',
      'languageTitle': 'Bahasa',
      'selectLanguageTitle': 'Pilih Bahasa',
      'logoutButton': 'Keluar',
      'logoutConfirmTitle': 'Keluar dari akun?',
      'logoutConfirmMessage': 'Kamu perlu login kembali untuk mengakses akun ini.',
      'cancel': 'Batal',
      'loginTitle': 'Masuk',
      'loginSubtitle': 'Silakan login menggunakan akun kamu.',
      'emailLabel': 'Email',
      'emailRequired': 'Email wajib diisi',
      'emailInvalid': 'Format email tidak valid',
      'passwordLabel': 'Password',
      'passwordRequired': 'Password wajib diisi',
      'showPassword': 'Tampilkan password',
      'hidePassword': 'Sembunyikan password',
      'rememberMe': 'Ingat saya',
      'loginButton': 'Login',
      'unexpectedError': 'Terjadi kesalahan',
    },
    'en': {
      'homeTitle': 'Home',
      'recommendedForYou': 'Recommended for you',
      'noRecommendations': 'No recommendations yet',
      'settingsTitle': 'Settings',
      'accountSection': 'Account',
      'preferencesSection': 'Preferences',
      'languageTitle': 'Language',
      'selectLanguageTitle': 'Select Language',
      'logoutButton': 'Logout',
      'logoutConfirmTitle': 'Log out of your account?',
      'logoutConfirmMessage': 'You will need to sign in again to access this account.',
      'cancel': 'Cancel',
      'loginTitle': 'Sign In',
      'loginSubtitle': 'Please sign in with your account.',
      'emailLabel': 'Email',
      'emailRequired': 'Email is required',
      'emailInvalid': 'Invalid email format',
      'passwordLabel': 'Password',
      'passwordRequired': 'Password is required',
      'showPassword': 'Show password',
      'hidePassword': 'Hide password',
      'rememberMe': 'Remember me',
      'loginButton': 'Login',
      'unexpectedError': 'Something went wrong',
    },
  };

  String _t(String key) {
    final current = _localizedValues[language.code];
    if (current != null && current.containsKey(key)) {
      return current[key]!;
    }
    return _localizedValues[AppLanguage.english.code]?[key] ?? key;
  }

  String get homeTitle => _t('homeTitle');
  String get recommendedForYou => _t('recommendedForYou');
  String get noRecommendations => _t('noRecommendations');
  String get settingsTitle => _t('settingsTitle');
  String get accountSection => _t('accountSection');
  String get preferencesSection => _t('preferencesSection');
  String get languageTitle => _t('languageTitle');
  String get selectLanguageTitle => _t('selectLanguageTitle');
  String get logoutButton => _t('logoutButton');
  String get logoutConfirmTitle => _t('logoutConfirmTitle');
  String get logoutConfirmMessage => _t('logoutConfirmMessage');
  String get cancel => _t('cancel');
  String get loginTitle => _t('loginTitle');
  String get loginSubtitle => _t('loginSubtitle');
  String get emailLabel => _t('emailLabel');
  String get emailRequired => _t('emailRequired');
  String get emailInvalid => _t('emailInvalid');
  String get passwordLabel => _t('passwordLabel');
  String get passwordRequired => _t('passwordRequired');
  String get showPassword => _t('showPassword');
  String get hidePassword => _t('hidePassword');
  String get rememberMe => _t('rememberMe');
  String get loginButton => _t('loginButton');
  String get unexpectedError => _t('unexpectedError');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLanguage.values.any(
    (lang) => lang.code == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(AppLanguage.fromCode(locale.languageCode));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
