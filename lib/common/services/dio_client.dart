import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vida_building_app/common/services/auth_interceptor.dart';
import 'package:vida_building_app/common/services/storage_service.dart';
import 'package:vida_building_app/common/values/api_endpoint.dart';

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(authStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.addAll([
    AuthInterceptor(() async => storage.accessToken),
    if (kDebugMode) LogInterceptor(requestBody: true, responseBody: true),
  ]);

  ref.onDispose(dio.close);
  return dio;
});
