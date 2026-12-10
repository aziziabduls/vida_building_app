import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vida_building_app/common/helpers/dio_guard.dart';
import 'package:vida_building_app/common/models/api_response.dart';
import 'package:vida_building_app/common/models/app_exception.dart';
import 'package:vida_building_app/common/models/auth_session.dart';
import 'package:vida_building_app/common/services/dio_client.dart';
import 'package:vida_building_app/common/values/api_endpoint.dart';
import 'package:vida_building_app/features/auth/data/models/login_request.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.watch(dioProvider)),
);

class AuthService {
  AuthService(this._dio);
  final Dio _dio;

  Future<ApiResponse<AuthSession>> login(
    LoginRequest request, {
    CancelToken? cancelToken,
  }) => guardDio(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: request.toJson(),
      cancelToken: cancelToken,
    );
    final body = res.data ?? const <String, dynamic>{};
    final rawMeta = body['meta'];
    final isGenPass =
        rawMeta is Map<String, dynamic> && rawMeta['isGenPass'] == true;

    return ApiResponse.fromJson(body, (raw) {
      if (raw is! Map<String, dynamic>) {
        throw const ServerException('Format data login tidak valid');
      }
      return AuthSession.fromJson(raw, isGenPass: isGenPass);
    });
  });

  Future<ApiResponse<void>> logout({
    CancelToken? cancelToken,
  }) => guardDio(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.logout,
      cancelToken: cancelToken,
    );
    final body = res.data ?? const <String, dynamic>{};
    return ApiResponse.fromJson(body, (_) {});
  });
}
