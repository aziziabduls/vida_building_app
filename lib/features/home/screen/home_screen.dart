// features/home/screen/home_screen.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vida_building_app/common/models/app_exception.dart';
import 'package:vida_building_app/common/shared/error_view.dart';
import 'package:vida_building_app/features/home/controller/home_controller.dart';
import 'package:vida_building_app/features/home/widget/recommended_event_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(homeControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
      ),
      body: events.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          message: error is AppException ? error.message : 'Terjadi kesalahan',
          onRetry: () => ref.invalidate(homeControllerProvider),
        ),
        data: (items) => RefreshIndicator(
          onRefresh: () => ref.read(homeControllerProvider.notifier).refresh(),
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Recommended for you',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Belum ada rekomendasi'),
                )
              else
                SizedBox(
                  height: 268,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) =>
                        RecommendedEventCard(event: items[i]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
