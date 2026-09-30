/// Single source of truth for safe JSON reads. Response models never cast,
/// null-check, or branch — they map fields through this class only.
/// ponytail: missing/non-primitive values fall back to typed defaults, so a
/// backend type change is fixed here, not in N models.
class JsonSource {
  final Map<String, dynamic> map;
  const JsonSource(this.map);

  String string(String key, [String fallback = '']) {
    final v = map[key];
    return v is String ? v : fallback;
  }

  String? stringOrNull(String key) {
    final v = map[key];
    return v is String ? v : null;
  }

  int integer(String key, [int fallback = 0]) {
    final v = map[key];
    return v is num ? v.toInt() : fallback;
  }

  int? integerOrNull(String key) {
    final v = map[key];
    return v is num ? v.toInt() : null;
  }

  double decimal(String key, [double fallback = 0]) {
    final v = map[key];
    return v is num ? v.toDouble() : fallback;
  }

  double? decimalOrNull(String key) {
    final v = map[key];
    return v is num ? v.toDouble() : null;
  }

  bool boolean(String key, [bool fallback = false]) {
    final v = map[key];
    return v is bool ? v : fallback;
  }

  List<JsonSource> list(String key) {
    final v = map[key];
    if (v is! List) return const [];
    return List.unmodifiable(
        v.whereType<Map>().map((e) => JsonSource(Map<String, dynamic>.from(e))));
  }

  List<String> stringList(String key) {
    final v = map[key];
    if (v is! List) return const [];
    return List.unmodifiable(
      v.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty),
    );
  }

  JsonSource? object(String key) {
    final v = map[key];
    return v is Map ? JsonSource(Map<String, dynamic>.from(v)) : null;
  }

  /// Optional nested object mapped through [fromJson]; null when absent.
  T? objectOf<T>(String key, T Function(JsonSource) fromJson) {
    final sub = object(key);
    return sub == null ? null : fromJson(sub);
  }

  /// Required nested object; defaults via [fromJson] on an empty map when
  /// absent so models never guard.
  JsonSource objectOrEmpty(String key) => object(key) ?? const JsonSource({});
}