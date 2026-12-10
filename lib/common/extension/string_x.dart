extension NullableStringX on String? {
  String? get nullIfEmpty {
    final v = this;
    return (v == null || v.isEmpty) ? null : v;
  }
}
