import 'dart:convert';

import '../../../core/error_handling/config_issue.dart';
import '../../route_stops/data/json_field_reader.dart';
import '../../route_stops/data/route_config_parser.dart';
import '../domain/map_package.dart';

/// Parses `assets/data/map_packages/*.json`.
class MapPackageParser {
  const MapPackageParser();

  static const int supportedSchemaVersion = 1;

  ParseResult<MapPackage> parse(String source, {required String file}) {
    final Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (e) {
      return ParseResult(null, [
        ConfigIssue.error(file, '', 'invalid JSON: ${e.message}'),
      ]);
    }
    if (decoded is! Map<String, dynamic>) {
      return ParseResult(null, [
        ConfigIssue.error(file, '', 'root must be a JSON object'),
      ]);
    }
    final r = JsonFieldReader(decoded, file: file);
    final schema = r.requiredInt('schema_version');
    if (schema != 0 && schema != supportedSchemaVersion) {
      r.error('schema_version', 'version $schema is not supported');
    }

    ZoomBand band(String key, {required int defMin, required int defMax}) {
      final o = r.object(key);
      final minZ = o?.optionalInt('min_zoom') ?? defMin;
      final maxZ = o?.optionalInt('max_zoom') ?? defMax;
      if (minZ < 0 || maxZ > 22 || minZ > maxZ) {
        r.error(key, 'zoom range $minZ–$maxZ is invalid');
      }
      return ZoomBand(
        minZoom: minZ,
        maxZoom: maxZ,
        bufferMeters: o?.doubleOr('buffer_meters', 1000) ?? 1000,
      );
    }

    final overview = band('overview', defMin: 6, defMax: 10);
    final corridor = band('corridor', defMin: 11, defMax: 14);
    final corridorObj = r.object('corridor', required: false);
    final limits = r.object('limits');

    final styleUrl = r.requiredString('style_url');
    if (styleUrl.isNotEmpty && !styleUrl.startsWith('https://')) {
      r.error('style_url', 'must be an https:// URL');
    }

    final pkg = MapPackage(
      routeId: r.requiredString('route_id'),
      packageVersion: r.requiredString('package_version'),
      styleUrl: styleUrl,
      overview: overview,
      corridor: corridor,
      chunkLengthMeters:
          corridorObj?.doubleOr('chunk_length_meters', 10000) ?? 10000,
      maxTilesPerRegion: limits?.optionalInt('max_tiles_per_region') ?? 1000,
      estimatedBytesPerTile:
          limits?.optionalInt('estimated_bytes_per_tile') ?? 40000,
      maxParallelRequests: limits?.optionalInt('max_parallel_requests') ?? 4,
    );
    if (pkg.maxTilesPerRegion < 1 || pkg.maxTilesPerRegion > 3000) {
      r.error(
        'limits.max_tiles_per_region',
        'must be 1–3000 (OpenFreeMap allows at most 3,000 per download)',
      );
    }
    if (pkg.maxParallelRequests < 1 || pkg.maxParallelRequests > 4) {
      r.error(
        'limits.max_parallel_requests',
        'must be 1–4 (OpenFreeMap allows at most 4)',
      );
    }
    return ParseResult(pkg, List.unmodifiable(r.issues));
  }
}
