// features/home/data/models/experience_summary.dart
class ExperienceHost {
  const ExperienceHost({
    required this.id,
    required this.name,
    required this.slug,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String slug;
  final String? avatarUrl;

  factory ExperienceHost.fromJson(Map<String, dynamic> json) => ExperienceHost(
    id: json['id'] as String,
    name: json['name'] as String? ?? '-',
    slug: json['slug'] as String? ?? '',
    avatarUrl: _nullIfEmpty(json['avatarUrl'] as String?),
  );
}

class RecommendedEvent {
  const RecommendedEvent({
    required this.id,
    required this.slug,
    required this.title,
    required this.kind,
    required this.status,
    required this.price,
    required this.startDate,
    required this.endDate,
    required this.venueName,
    required this.capacity,
    required this.registeredCount,
    required this.views,
    required this.host,
    required this.category,
    required this.summary,
    required this.isSaved,
    required this.soldOut,
    this.coverImageUrl,
    this.thumbnailImageUrl,
  });

  final String id;
  final String slug;
  final String title;
  final String kind; // contoh: "event"
  final String status; // contoh: "ongoing"
  final num price;
  final DateTime startDate;
  final DateTime endDate;
  final String venueName;
  final int capacity;
  final int registeredCount;
  final int views;
  final ExperienceHost host;
  final String category;
  final String summary;
  final String? coverImageUrl;
  final String? thumbnailImageUrl;
  final bool isSaved;
  final bool soldOut;

  bool get isFree => price == 0;
  int get spotsLeft => capacity - registeredCount;

  factory RecommendedEvent.fromJson(Map<String, dynamic> json) =>
      RecommendedEvent(
        id: json['id'] as String,
        slug: json['slug'] as String? ?? '',
        title: json['title'] as String? ?? '-',
        kind: json['kind'] as String? ?? '',
        status: json['status'] as String? ?? '',
        price: json['price'] as num? ?? 0,
        startDate: DateTime.parse(json['startDate'] as String).toLocal(),
        endDate: DateTime.parse(json['endDate'] as String).toLocal(),
        venueName: json['venueName'] as String? ?? '',
        capacity: (json['capacity'] as num?)?.toInt() ?? 0,
        registeredCount: (json['registeredCount'] as num?)?.toInt() ?? 0,
        views: (json['views'] as num?)?.toInt() ?? 0,
        host: ExperienceHost.fromJson(json['host'] as Map<String, dynamic>),
        category: json['category'] as String? ?? '',
        summary: json['summary'] as String? ?? '',
        coverImageUrl: _nullIfEmpty(json['coverImageUrl'] as String?),
        thumbnailImageUrl: _nullIfEmpty(json['thumbnailImageUrl'] as String?),
        isSaved: json['isSaved'] as bool? ?? false,
        soldOut: json['soldOut'] as bool? ?? false,
      );
}

String? _nullIfEmpty(String? value) =>
    (value == null || value.isEmpty) ? null : value;
