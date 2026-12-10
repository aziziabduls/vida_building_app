import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vida_building_app/common/models/app_exception.dart';
import 'package:vida_building_app/common/models/auth_session.dart';
import 'package:vida_building_app/common/services/storage_service.dart';
import 'package:vida_building_app/features/auth/data/models/login_request.dart';
import 'package:vida_building_app/features/auth/data/service/auth_service.dart';

final authControllerProvider =
    NotifierProvider<AuthController, AuthSession?>(AuthController.new);

class AuthController extends Notifier<AuthSession?> {
  @override
  AuthSession? build() => ref.read(authStorageProvider).readSession();

  Future<void> setSession(
    AuthSession session, {
    bool persist = true,
  }) async {
    await ref.read(authStorageProvider).saveSession(session, persist: persist);
    state = session;
  }

  Future<void> logout() async {
    await ref.read(authStorageProvider).clearSession();
    state = null;
  }
}

final loginControllerProvider =
    AsyncNotifierProvider.autoDispose<LoginController, void>(
      LoginController.new,
    );

class LoginController extends AsyncNotifier<void> {
  CancelToken? _cancelToken;

  @override
  void build() {
    ref.onDispose(() => _cancelToken?.cancel());
  }

  Future<AuthSession?> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    if (state.isLoading) return null;

    _cancelToken?.cancel();
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    state = const AsyncLoading();
    try {
      final response = await ref.read(authServiceProvider).login(
        LoginRequest(
          email: email,
          password: password,
          rememberMe: rememberMe,
        ),
        cancelToken: cancelToken,
      );
      if (!ref.mounted) return null;

      await ref
          .read(authControllerProvider.notifier)
          .setSession(response.data, persist: rememberMe);
      if (!ref.mounted) return null;

      state = const AsyncData(null);
      return response.data;
    } catch (error, stackTrace) {
      if (!ref.mounted || cancelToken.isCancelled) return null;
      state = AsyncError(error, stackTrace);
      return null;
    }
  }
}

final logoutControllerProvider =
    AsyncNotifierProvider.autoDispose<LogoutController, void>(
      LogoutController.new,
    );

class LogoutController extends AsyncNotifier<void> {
  CancelToken? _cancelToken;

  @override
  void build() {
    ref.onDispose(() => _cancelToken?.cancel());
  }

  Future<bool> logout() async {
    if (state.isLoading) return false;

    _cancelToken?.cancel();
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    state = const AsyncLoading();
    try {
      await ref.read(authServiceProvider).logout(cancelToken: cancelToken);
      if (!ref.mounted) return false;

      await ref.read(authControllerProvider.notifier).logout();
      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } on UnauthorizedException {
      if (!ref.mounted) return false;

      // Token sudah tidak valid di server; tetap bersihkan sesi lokal.
      await ref.read(authControllerProvider.notifier).logout();
      if (!ref.mounted) return false;

      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      if (!ref.mounted || cancelToken.isCancelled) return false;
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
