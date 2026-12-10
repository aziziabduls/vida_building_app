import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vida_building_app/common/localization/app_localizations.dart';
import 'package:vida_building_app/common/models/app_exception.dart';
import 'package:vida_building_app/common/services/storage_service.dart';
import 'package:vida_building_app/features/auth/controller/auth_controller.dart';
import 'package:vida_building_app/features/auth/screen/login_screen.dart';
import 'package:vida_building_app/features/home/screen/home_screen.dart';
import 'package:vida_building_app/features/settings/controller/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      retry: _retry,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    ),
  );
}

// Riverpod 3 otomatis me-retry provider yang gagal.
// Batasi hanya untuk error jaringan, dengan jeda 1s, 2s, 4s.
Duration? _retry(int retryCount, Object error) {
  if (error is NetworkException && retryCount < 3) {
    return Duration(seconds: 1 << retryCount);
  }
  return null;
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider);
    final language = ref.watch(localeControllerProvider);

    return M3EMaterialApp(
      title: 'My App',
      debugShowCheckedModeBanner: false,
      autoTheming: false,
      theme: ThemeData.light(useMaterial3: true),
      dynamicColoring: true,
      data: M3EThemeData.light(
        seedColor: const Color(0xFF6750A4),
      ),
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      drawUnderSystemBars: true,
      home: session == null ? const LoginScreen() : const HomeScreen(),
    );
  }
}
