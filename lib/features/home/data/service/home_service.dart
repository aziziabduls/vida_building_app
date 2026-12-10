// features/home/data/service/home_service.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vida_building_app/common/helpers/dio_guard.dart';
import 'package:vida_building_app/common/models/api_response.dart';
import 'package:vida_building_app/common/services/dio_client.dart';
import 'package:vida_building_app/common/values/api_endpoint.dart';
import 'package:vida_building_app/features/home/data/models/recommended_event.dart';

final homeServiceProvider = Provider<HomeService>(
  (ref) => HomeService(ref.watch(dioProvider)),
);

class HomeService {
  HomeService(this._dio);
  final Dio _dio;

  Future<ApiResponse<List<RecommendedEvent>>> fetchRecommended({
    CancelToken? cancelToken,
  }) => guardDio(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.recommendedForYou,
      cancelToken: cancelToken,
    );
    return ApiResponse.list(
      res.data ?? const <String, dynamic>{},
      RecommendedEvent.fromJson,
    );
  });
}
