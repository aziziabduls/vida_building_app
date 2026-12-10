import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vida_building_app/common/models/app_exception.dart';
import 'package:vida_building_app/common/services/dio_client.dart';
import 'package:vida_building_app/common/services/storage_service.dart';
import 'package:vida_building_app/common/values/api_endpoint.dart';
import 'package:vida_building_app/features/auth/controller/auth_controller.dart';
import 'package:vida_building_app/features/auth/data/models/login_request.dart';
import 'package:vida_building_app/features/auth/data/service/auth_service.dart';
import 'package:vida_building_app/features/auth/screen/login_screen.dart';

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

Map<String, dynamic> _sampleLoginResponse({
  String? expiresAt,
  bool isGenPass = false,
}) => {
  'success': true,
  'message': 'Login successful',
  'data': {
    'user': {
      'id': '83a291c8-096f-44f0-b941-c9ba83552af2',
      'fullName': 'Abdul Azizi Gattens',
      'email': 'aziziabdul95@gmail.com',
      'phone': '+6282299328390',
      'avatarUrl': null,
      'role': 'participant',
      'hasPassword': true,
      'isGoogleLinked': true,
      'emailVerifiedAt': '2026-11-25T15:23:01.464+07:00',
      'createdAt': '2026-11-25T15:22:42.960+07:00',
    },
    'tokenType': 'Bearer',
    'accessToken': 'access-token-123',
    'refreshToken': 'refresh-token-456',
    'expiresIn': 604800,
    'expiresAt': expiresAt ??
        DateTime.now().add(const Duration(days: 7)).toIso8601String(),
  },
  'meta': {'isGenPass': isGenPass},
};

void main() {
  group('LoginRequest', () {
    test('serializes trimmed email, password, and rememberMe', () {
      const req = LoginRequest(
        email: '  aziziabdul95@gmail.com ',
        password: '0980Azizi_',
        rememberMe: true,
      );

      expect(req.toJson(), {
        'email': 'aziziabdul95@gmail.com',
        'password': '0980Azizi_',
        'rememberMe': true,
      });
    });
  });

  group('AuthService.login', () {
    test('posts to /auth/login and parses AuthSession + meta.isGenPass', () async {
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse(
          _sampleLoginResponse(
            expiresAt: '2026-12-17T17:45:48.273+07:00',
            isGenPass: true,
          ),
        ),
      );
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;

      final service = AuthService(dio);
      final res = await service.login(
        const LoginRequest(
          email: 'aziziabdul95@gmail.com',
          password: '0980Azizi_',
          rememberMe: true,
        ),
      );

      expect(adapter.lastOptions?.method, 'POST');
      expect(adapter.lastOptions?.path, '/auth/login');
      expect(adapter.lastOptions?.data, {
        'email': 'aziziabdul95@gmail.com',
        'password': '0980Azizi_',
        'rememberMe': true,
      });

      expect(res.success, isTrue);
      expect(res.message, 'Login successful');
      expect(res.data.user.id, '83a291c8-096f-44f0-b941-c9ba83552af2');
      expect(res.data.user.fullName, 'Abdul Azizi Gattens');
      expect(res.data.user.phone, '+6282299328390');
      expect(res.data.user.avatarUrl, isNull);
      expect(res.data.user.role, 'participant');
      expect(res.data.user.isEmailVerified, isTrue);
      expect(res.data.tokenType, 'Bearer');
      expect(res.data.accessToken, 'access-token-123');
      expect(res.data.refreshToken, 'refresh-token-456');
      expect(res.data.expiresIn, 604800);
      expect(res.data.isGenPass, isTrue);
    });

    test('throws UnauthorizedException with server message on 401', () async {
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse(
          {'success': false, 'message': 'Invalid email or password'},
          statusCode: 401,
        ),
      );
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;

      final service = AuthService(dio);
      await expectLater(
        () => service.login(
          const LoginRequest(
            email: 'aziziabdul95@gmail.com',
            password: 'wrong',
          ),
        ),
        throwsA(
          isA<UnauthorizedException>().having(
            (e) => e.message,
            'message',
            'Invalid email or password',
          ),
        ),
      );
    });

    test('throws ServerException when success is false', () async {
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse(
          {'success': false, 'message': 'Account locked'},
        ),
      );
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;

      final service = AuthService(dio);
      await expectLater(
        () => service.login(
          const LoginRequest(
            email: 'aziziabdul95@gmail.com',
            password: '0980Azizi_',
          ),
        ),
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Account locked',
          ),
        ),
      );
    });
  });

  group('AuthStorage', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('persists session when persist is true and restores it', () async {
      final prefs = await SharedPreferences.getInstance();
      final storage = AuthStorage(prefs);

      final dio = Dio()
        ..httpClientAdapter = _FakeHttpClientAdapter(
          (_) async => _jsonResponse(_sampleLoginResponse()),
        );
      final session = (await AuthService(dio).login(
        const LoginRequest(
          email: 'aziziabdul95@gmail.com',
          password: '0980Azizi_',
          rememberMe: true,
        ),
      ))
          .data;

      await storage.saveSession(session, persist: true);

      final freshStorage = AuthStorage(prefs);
      final restored = freshStorage.readSession();
      expect(restored?.accessToken, 'access-token-123');
      expect(freshStorage.accessToken, 'access-token-123');

      await freshStorage.clearSession();
      expect(freshStorage.readSession(), isNull);
    });

    test('keeps session in memory only when persist is false', () async {
      final prefs = await SharedPreferences.getInstance();
      final storage = AuthStorage(prefs);

      final dio = Dio()
        ..httpClientAdapter = _FakeHttpClientAdapter(
          (_) async => _jsonResponse(_sampleLoginResponse()),
        );
      final session = (await AuthService(dio).login(
        const LoginRequest(
          email: 'aziziabdul95@gmail.com',
          password: '0980Azizi_',
        ),
      ))
          .data;

      await storage.saveSession(session, persist: false);
      expect(storage.accessToken, 'access-token-123');

      final freshStorage = AuthStorage(prefs);
      expect(freshStorage.readSession(), isNull);
    });
  });

  group('LoginScreen', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('validates and submits login with rememberMe', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse(_sampleLoginResponse()),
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

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      // Submit empty form -> validation errors
      await tester.tap(find.text('Login'));
      await tester.pump();
      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Password wajib diisi'), findsOneWidget);

      // Fill email, password, and check rememberMe
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'aziziabdul95@gmail.com',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        '0980Azizi_',
      );
      await tester.tap(find.byType(CheckboxListTile));
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(adapter.lastOptions?.data, {
        'email': 'aziziabdul95@gmail.com',
        'password': '0980Azizi_',
        'rememberMe': true,
      });
      expect(
        container.read(authControllerProvider)?.user.email,
        'aziziabdul95@gmail.com',
      );
    });

    testWidgets('shows snackbar when login fails', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse(
          {'success': false, 'message': 'Invalid email or password'},
          statusCode: 401,
        ),
      );
      final dio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl))
        ..httpClientAdapter = adapter;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            dioProvider.overrideWithValue(dio),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'aziziabdul95@gmail.com',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'wrongpass',
      );
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(find.text('Invalid email or password'), findsOneWidget);
    });
  });
}
