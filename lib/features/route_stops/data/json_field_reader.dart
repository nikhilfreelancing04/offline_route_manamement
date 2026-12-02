import '../../../core/error_handling/config_issue.dart';
import '../../../core/navigation_engine/geo_point.dart';

/// Reads typed fields from a decoded JSON object and records a
/// [ConfigIssue] for every missing or mistyped field instead of throwing, so
/// that one load reports all problems in a file at once.
class JsonFieldReader {
  JsonFieldReader(this.json, {required this.file, this.basePath = ''})
    : issues = <ConfigIssue>[];

  JsonFieldReader._child(this.json, this.file, this.basePath, this.issues);

  final Map<String, dynamic> json;
  final String file;
  final String basePath;
  final List<ConfigIssue> issues;

  String _path(String key) => basePath.isEmpty ? key : '$basePath.$key';

  void error(String key, String message) =>
      issues.add(ConfigIssue.error(file, _path(key), message));

  void warning(String key, String message) =>
      issues.add(ConfigIssue.warning(file, _path(key), message));

  JsonFieldReader? object(String key, {bool required = true}) {
    final v = json[key];
    if (v == null) {
      if (required) error(key, 'is required');
      return null;
    }
    if (v is! Map<String, dynamic>) {
      error(key, 'must be an object');
      return null;
    }
    return JsonFieldReader._child(v, file, _path(key), issues);
  }

  List<JsonFieldReader> objectList(String key) {
    final v = json[key];
    if (v is! List) {
      error(key, 'must be an array');
      return const [];
    }
    final result = <JsonFieldReader>[];
    for (var i = 0; i < v.length; i++) {
      final item = v[i];
      final itemPath = '${_path(key)}[$i]';
      if (item is Map<String, dynamic>) {
        result.add(JsonFieldReader._child(item, file, itemPath, issues));
      } else {
        issues.add(ConfigIssue.error(file, itemPath, 'must be an object'));
      }
    }
    return result;
  }

  String requiredString(String key) {
    final v = json[key];
    if (v is String && v.trim().isNotEmpty) return v;
    error(key, v == null ? 'is required' : 'must be a non-empty string');
    return '';
  }

  String? optionalString(String key) {
    final v = json[key];
    if (v == null) return null;
    if (v is String) return v.trim().isEmpty ? null : v;
    error(key, 'must be a string or null');
    return null;
  }

  int requiredInt(String key) {
    final v = json[key];
    if (v is int) return v;
    error(key, v == null ? 'is required' : 'must be an integer');
    return 0;
  }

  int? optionalInt(String key) {
    final v = json[key];
    if (v == null) return null;
    if (v is int) return v;
    error(key, 'must be an integer or null');
    return null;
  }

  double? optionalDouble(String key) {
    final v = json[key];
    if (v == null) return null;
    if (v is num) return v.toDouble();
    error(key, 'must be a number or null');
    return null;
  }

  /// Uses [fallback] when the key is absent; records an error when present
  /// but not numeric.
  double doubleOr(String key, double fallback) {
    final v = json[key];
    if (v == null) return fallback;
    if (v is num) return v.toDouble();
    error(key, 'must be a number');
    return fallback;
  }

  bool boolOr(String key, bool fallback) {
    final v = json[key];
    if (v == null) return fallback;
    if (v is bool) return v;
    error(key, 'must be true or false');
    return fallback;
  }

  DateTime? optionalDateTime(String key) {
    final s = optionalString(key);
    if (s == null) return null;
    final d = DateTime.tryParse(s);
    if (d == null) error(key, 'must be an ISO-8601 date/time');
    return d;
  }

  /// Reads `latitude`/`longitude` from this object. Both null → null (not
  /// yet supplied). Only one present, or out of range → error.
  GeoPoint? optionalLatLng({
    String latKey = 'latitude',
    String lngKey = 'longitude',
  }) {
    final lat = optionalDouble(latKey);
    final lng = optionalDouble(lngKey);
    if (lat == null && lng == null) return null;
    if (lat == null || lng == null) {
      error(
        lat == null ? latKey : lngKey,
        'latitude and longitude must both be set or both be null',
      );
      return null;
    }
    final p = GeoPoint(lat, lng);
    if (!p.isValidWgs84) {
      error(latKey, 'coordinate ($lat, $lng) is outside WGS84 range');
      return null;
    }
    if (!IndiaBounds.contains(p)) {
      error(
        latKey,
        'coordinate ($lat, $lng) is outside India; check for swapped latitude/longitude',
      );
      return null;
    }
    return p;
  }

  T enumValue<T>(String key, Map<String, T> values, {T? fallback}) {
    final v = json[key];
    if (v is String && values.containsKey(v)) return values[v] as T;
    if (v == null && fallback != null) return fallback;
    error(key, 'must be one of: ${values.keys.join(', ')}');
    return fallback ?? values.values.first;
  }

  T? optionalEnumValue<T>(String key, Map<String, T> values) {
    final v = json[key];
    if (v == null) return null;
    if (v is String && values.containsKey(v)) return values[v];
    error(key, 'must be null or one of: ${values.keys.join(', ')}');
    return null;
  }
}
