import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/navigation_engine/route_geometry_codec.dart';
import '../../route_stops/data/route_repository.dart';
import '../domain/custom_route_draft.dart';
import 'custom_route_files.dart';

/// A driver's route as stored: the choices and the road line.
class StoredCustomRoute {
  const StoredCustomRoute({required this.draft, required this.geometryGeoJson});
  final CustomRouteDraft draft;
  final String geometryGeoJson;
}

/// Saves the driver's routes in the local database.
class CustomRouteStore {
  CustomRouteStore(this._db);
  final AppDatabase _db;

  Future<List<String>> routeIds() async {
    final rows = await (_db.select(
      _db.customRoutes,
    )..orderBy([(r) => OrderingTerm.asc(r.createdAt)])).get();
    return [for (final r in rows) r.routeId];
  }

  Future<StoredCustomRoute?> load(String routeId) async {
    final row = await (_db.select(
      _db.customRoutes,
    )..where((r) => r.routeId.equals(routeId))).getSingleOrNull();
    if (row == null) return null;
    return StoredCustomRoute(
      draft: CustomRouteDraft.fromJson(
        jsonDecode(row.draftJson) as Map<String, dynamic>,
      ),
      geometryGeoJson: row.geometryGeoJson,
    );
  }

  /// Inserts or replaces a route. The revision is bumped on every save.
  Future<CustomRouteDraft> save(
    CustomRouteDraft draft, {
    required List<GeoPoint> geometry,
    required DateTime now,
  }) async {
    final existing = await load(draft.routeId);
    final saved = draft.copyWith(
      revision: existing == null ? 1 : existing.draft.revision + 1,
    );
    await _db
        .into(_db.customRoutes)
        .insertOnConflictUpdate(
          CustomRoutesCompanion.insert(
            routeId: saved.routeId,
            name: saved.name,
            draftJson: jsonEncode(saved.toJson()),
            geometryGeoJson: RouteGeometryCodec.toGeoJson(
              geometry,
              properties: {'source': 'road route calculated on the phone'},
            ),
            createdAt: existing == null
                ? now
                : (await _createdAt(saved.routeId)) ?? now,
            updatedAt: now,
          ),
        );
    return saved;
  }

  /// Saves new stops without touching the road line.
  Future<CustomRouteDraft?> saveStops(
    String routeId,
    List<CustomStop> stops, {
    required DateTime now,
  }) async {
    final existing = await load(routeId);
    if (existing == null) return null;
    final saved = existing.draft.copyWith(
      stops: stops,
      revision: existing.draft.revision + 1,
    );
    await (_db.update(
      _db.customRoutes,
    )..where((r) => r.routeId.equals(routeId))).write(
      CustomRoutesCompanion(
        draftJson: Value(jsonEncode(saved.toJson())),
        updatedAt: Value(now),
      ),
    );
    return saved;
  }

  Future<void> delete(String routeId) => (_db.delete(
    _db.customRoutes,
  )..where((r) => r.routeId.equals(routeId))).go();

  Future<DateTime?> _createdAt(String routeId) async => (await (_db.select(
    _db.customRoutes,
  )..where((r) => r.routeId.equals(routeId))).getSingleOrNull())?.createdAt;

  /// Serves a stored route as the files under [CustomRouteFiles.prefix].
  Future<String?> readFile(String path) async {
    final parsed = CustomRouteFiles.parsePath(path);
    if (parsed == null) return null;
    final stored = await load(parsed.routeId);
    if (stored == null) return null;
    final d = stored.draft;
    return switch (parsed.file) {
      'route.json' => CustomRouteFiles.routeJson(d),
      'stops.json' => CustomRouteFiles.stopsJson(d),
      'route.geojson' => stored.geometryGeoJson,
      'map.json' => CustomRouteFiles.mapPackageJson(d),
      _ => null,
    };
  }
}

/// Reads bundled files from [bundled] and driver routes from [store].
class CombinedRouteConfigSource implements RouteConfigSource {
  CombinedRouteConfigSource(this.bundled, this.store);
  final RouteConfigSource bundled;
  final CustomRouteStore store;

  @override
  Future<String?> read(String relativePath) =>
      relativePath.startsWith(CustomRouteFiles.prefix)
      ? store.readFile(relativePath)
      : bundled.read(relativePath);
}
