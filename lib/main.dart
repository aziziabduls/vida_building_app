import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:vida_building_app/common/models/app_exception.dart';
import 'package:vida_building_app/features/home/screen/home_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      retry: _retry,
      child: MyApp(),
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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return M3EMaterialApp(
      title: 'My App',
      debugShowCheckedModeBanner: false,
      autoTheming: false,
      theme: ThemeData.light(useMaterial3: true),
      dynamicColoring: true,
      data: M3EThemeData.light(
        seedColor: const Color(0xFF6750A4),
      ),
      drawUnderSystemBars: true,
      home: const HomeScreen(),
    );
  }
}
