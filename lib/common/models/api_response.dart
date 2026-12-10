import 'app_exception.dart';

class PageMeta {
  const PageMeta({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int perPage;
  final int total;
  final int totalPages;

  bool get hasNext => page < totalPages;

  factory PageMeta.fromJson(Map<String, dynamic> json) => PageMeta(
    page: (json['page'] as num?)?.toInt() ?? 1,
    perPage: (json['perPage'] as num?)?.toInt() ?? 0,
    total: (json['total'] as num?)?.toInt() ?? 0,
    totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
  );
}

/// Bentuk response default backend: { success, message, data, meta? }
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.message,
    required this.data,
    this.meta,
  });

  final bool success;
  final String message;
  final T data;
  final PageMeta? meta; // hanya ada di endpoint yang berpagination

  /// [fromData] mengubah isi `data` (objek atau list) menjadi T.
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? data) fromData,
  ) {
    final message = json['message'] as String? ?? '';

    // Backend bisa membalas 200 tapi success:false
    if (json['success'] == false) {
      throw ServerException(message.isEmpty ? 'Permintaan gagal' : message);
    }

    final rawMeta = json['meta'];
    return ApiResponse(
      success: true,
      message: message,
      data: fromData(json['data']),
      meta: rawMeta is Map<String, dynamic> ? PageMeta.fromJson(rawMeta) : null,
    );
  }

  /// Shortcut untuk endpoint yang `data`-nya berupa list.
  static ApiResponse<List<E>> list<E>(
    Map<String, dynamic> json,
    E Function(Map<String, dynamic>) itemFromJson,
  ) => ApiResponse<List<E>>.fromJson(
    json,
    (raw) => raw is List
        ? raw.whereType<Map<String, dynamic>>().map(itemFromJson).toList()
        : <E>[],
  );
}
