// features/home/controller/home_controller.dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vida_building_app/features/home/data/models/recommended_event.dart';
import 'package:vida_building_app/features/home/data/service/home_service.dart';

// features/home/controller/home_controller.dart
final homeControllerProvider =
    AsyncNotifierProvider.autoDispose<HomeController, List<RecommendedEvent>>(
      HomeController.new,
    );

class HomeController extends AsyncNotifier<List<RecommendedEvent>> {
  @override
  Future<List<RecommendedEvent>> build() async {
    final cancelToken = CancelToken();
    ref.onDispose(cancelToken.cancel);

    final response = await ref
        .watch(homeServiceProvider)
        .fetchRecommended(cancelToken: cancelToken);

    return response.data;
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
