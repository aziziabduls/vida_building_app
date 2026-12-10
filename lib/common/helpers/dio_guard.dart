import 'package:dio/dio.dart';

import '../models/app_exception.dart';

Future<T> guardDio<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e) {
    throw e.toAppException();
  }
}

extension DioExceptionX on DioException {
  AppException toAppException() => switch (type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => const NetworkException(),
    DioExceptionType.badResponse => switch (response?.statusCode) {
      401 => UnauthorizedException(
        _messageFrom(response?.data) ?? 'Sesi berakhir, silakan login lagi',
      ),
      final code => ServerException(
        _messageFrom(response?.data) ?? 'Server bermasalah',
        statusCode: code,
      ),
    },
    _ => const UnknownException(),
  };
}

String? _messageFrom(Object? data) =>
    data is Map<String, dynamic> ? data['message'] as String? : null;
