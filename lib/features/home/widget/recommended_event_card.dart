// features/home/widget/recommended_event_card.dart
import 'package:material_ui/material_ui.dart';
import 'package:vida_building_app/features/home/data/models/recommended_event.dart';
import 'package:vida_building_app/features/home/widget/image_widget.dart';

class RecommendedEventCard extends StatelessWidget {
  const RecommendedEventCard({super.key, required this.event});
  final RecommendedEvent event;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: 280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: BlurredBackdropImage(imageUrl: event.coverImageUrl),
          ),
          Container(
            color: Colors.transparent,
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  event.host.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
