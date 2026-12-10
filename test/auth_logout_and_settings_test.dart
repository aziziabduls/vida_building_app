import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vida_building_app/common/localization/app_localizations.dart';
import 'package:vida_building_app/common/models/app_user.dart';
import 'package:vida_building_app/common/models/auth_session.dart';
import 'package:vida_building_app/common/services/dio_client.dart';
import 'package:vida_building_app/common/services/storage_service.dart';
import 'package:vida_building_app/common/values/api_endpoint.dart';
import 'package:vida_building_app/features/auth/controller/auth_controller.dart';
import 'package:vida_building_app/features/auth/data/service/auth_service.dart';
import 'package:vida_building_app/features/settings/controller/settings_controller.dart';
import 'package:vida_building_app/features/settings/screen/settings_screen.dart';

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  RequestOptions? lastOptions;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    lastOptions = options;
    return handler(options);
  }
}

ResponseBody _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

AuthSession _sampleSession() => AuthSession(
  user: AppUser(
    id: '83a291c8-096f-44f0-b941-c9ba83552af2',
    fullName: 'Abdul Azizi Gattens',
    email: 'aziziabdul95@gmail.com',
    phone: '+6282299328390',
    role: 'participant',
    hasPassword: true,
    isGoogleLinked: true,
    emailVerifiedAt: DateTime.now().subtract(const Duration(days: 1)),
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  tokenType: 'Bearer',
  accessToken: 'access-token-123',
  refreshToken: 'refresh-token-456',
  expiresIn: 604800,
  expiresAt: DateTime.now().add(const Duration(days: 7)),
);

void main() {
  group('AuthService.logout', () {
    test(
      'posts to /auth/logout with empty payload and parses response',
      () async {
        final adapter = _FakeHttpClientAdapter(
          (_) async => _jsonResponse({
            'success': true,
            'message': 'Logout successful',
            'data': null,
            'meta': null,
          }),
        );
        final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
          ..httpClientAdapter = adapter;

        final res = await AuthService(dio).logout();

        expect(adapter.lastOptions?.method, 'POST');
        expect(adapter.lastOptions?.path, '/auth/logout');
        expect(adapter.lastOptions?.data, isNull);
        expect(res.success, isTrue);
        expect(res.message, 'Logout successful');
      },
    );
  });

  group('LogoutController & LocaleController', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('logout clears session on success', () async {
      final prefs = await SharedPreferences.getInstance();
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse({
          'success': true,
          'message': 'Logout successful',
          'data': null,
          'meta': null,
        }),
      );
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          dioProvider.overrideWithValue(dio),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(authControllerProvider.notifier)
          .setSession(_sampleSession());
      expect(container.read(authControllerProvider), isNotNull);

      final sub = container.listen(logoutControllerProvider, (_, _) {});
      addTearDown(sub.close);

      final ok = await container
          .read(logoutControllerProvider.notifier)
          .logout();
      expect(ok, isTrue);
      expect(container.read(authControllerProvider), isNull);
    });

    test('logout still clears local session on 401 Unauthorized', () async {
      final prefs = await SharedPreferences.getInstance();
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse(
          {'success': false, 'message': 'Token expired'},
          statusCode: 401,
        ),
      );
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          dioProvider.overrideWithValue(dio),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(authControllerProvider.notifier)
          .setSession(_sampleSession());

      final sub = container.listen(logoutControllerProvider, (_, _) {});
      addTearDown(sub.close);

      final ok = await container
          .read(logoutControllerProvider.notifier)
          .logout();
      expect(ok, isTrue);
      expect(container.read(authControllerProvider), isNull);
    });

    test('localeController persists selected language', () async {
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      expect(container.read(localeControllerProvider), AppLanguage.indonesian);

      await container
          .read(localeControllerProvider.notifier)
          .setLanguage(AppLanguage.english);
      expect(container.read(localeControllerProvider), AppLanguage.english);

      final container2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container2.dispose);
      expect(container2.read(localeControllerProvider), AppLanguage.english);
    });
  });

  group('SettingsScreen', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('changes language and logs out after confirmation', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse({
          'success': true,
          'message': 'Logout successful',
          'data': null,
          'meta': null,
        }),
      );
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          dioProvider.overrideWithValue(dio),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(authControllerProvider.notifier)
          .setSession(_sampleSession());

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) {
              final lang = ref.watch(localeControllerProvider);
              return MaterialApp(
                locale: lang.locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                home: const SettingsScreen(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Bahasa Indonesia'), findsOneWidget);

      // Switch language to English
      await tester.tap(find.text('Bahasa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);

      // Tap Logout and confirm
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      expect(find.text('Log out of your account?'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Logout'),
        ),
      );
      await tester.pumpAndSettle();

      expect(adapter.lastOptions?.path, '/auth/logout');
      expect(container.read(authControllerProvider), isNull);
    });
  });
}
