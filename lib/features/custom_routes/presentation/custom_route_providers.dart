import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/navigation_engine/route_geometry_codec.dart';
import '../../../core/navigation_engine/route_polyline.dart';
import '../../journeys/presentation/journey_providers.dart';
import '../../navigation/presentation/navigation_providers.dart';
import '../../offline_maps/presentation/offline_map_providers.dart';
import '../../route_stops/domain/route_stop.dart';
import '../../route_stops/presentation/route_providers.dart';
import '../data/custom_route_files.dart';
import '../data/osrm_road_router.dart';
import '../domain/custom_route_draft.dart';
import '../domain/road_router.dart';
import '../domain/stop_position_check.dart';

final roadRouterProvider = Provider<RoadRouter>((ref) => OsrmRoadRouter());

/// Which point the next tap on the map sets.
enum PickTarget { start, destination, via }

class RouteEditorState {
  const RouteEditorState({
    required this.routeId,
    required this.isNew,
    this.loading = false,
    this.name = '',
    this.start,
    this.destination,
    this.via = const [],
    this.stops = const [],
    this.target = PickTarget.start,
    this.road,
    this.routing = false,
    this.routeError,
    this.saving = false,
    this.saveError,
  });

  final String routeId;
  final bool isNew;
  final bool loading;
  final String name;
  final PickedPlace? start;
  final PickedPlace? destination;
  final List<GeoPoint> via;

  /// Kept from the saved route when editing it.
  final List<CustomStop> stops;
  final PickTarget target;
  final RoadRoute? road;
  final bool routing;
  final String? routeError;
  final bool saving;
  final String? saveError;

  bool get hasEnds => start != null && destination != null;

  String get effectiveName {
    final n = name.trim();
    if (n.isNotEmpty) return n;
    if (start != null && destination != null) {
      return '${start!.name} to ${destination!.name}';
    }
    return '';
  }

  bool get canSave =>
      hasEnds && road != null && !routing && !saving && !loading;

  RouteEditorState copyWith({
    bool? loading,
    String? name,
    PickedPlace? start,
    PickedPlace? destination,
    List<GeoPoint>? via,
    List<CustomStop>? stops,
    PickTarget? target,
    RoadRoute? road,
    bool clearRoad = false,
    bool? routing,
    String? routeError,
    bool clearRouteError = false,
    bool? saving,
    String? saveError,
    bool clearSaveError = false,
  }) => RouteEditorState(
    routeId: routeId,
    isNew: isNew,
    loading: loading ?? this.loading,
    name: name ?? this.name,
    start: start ?? this.start,
    destination: destination ?? this.destination,
    via: via ?? this.via,
    stops: stops ?? this.stops,
    target: target ?? this.target,
    road: clearRoad ? null : (road ?? this.road),
    routing: routing ?? this.routing,
    routeError: clearRouteError ? null : (routeError ?? this.routeError),
    saving: saving ?? this.saving,
    saveError: clearSaveError ? null : (saveError ?? this.saveError),
  );
}

/// Creates or edits one driver route. The argument is the route id to edit,
/// or null for a new route.
final routeEditorProvider = NotifierProvider.autoDispose
    .family<RouteEditorController, RouteEditorState, String?>(
      RouteEditorController.new,
    );

class RouteEditorController extends Notifier<RouteEditorState> {
  RouteEditorController(this.editRouteId);

  final String? editRouteId;
  int _routeRequest = 0;

  @override
  RouteEditorState build() {
    final id = editRouteId;
    if (id == null) {
      final now = ref.read(clockProvider)();
      return RouteEditorState(
        routeId: 'route_${now.millisecondsSinceEpoch}',
        isNew: true,
      );
    }
    unawaited(_load(id));
    return RouteEditorState(routeId: id, isNew: false, loading: true);
  }

  Future<void> _load(String id) async {
    final stored = await ref.read(customRouteStoreProvider).load(id);
    if (!ref.mounted) return;
    if (stored == null) {
      state = state.copyWith(
        loading: false,
        saveError: 'This route no longer exists.',
      );
      return;
    }
    final d = stored.draft;
    final points = RouteGeometryCodec.parseGeoJson(stored.geometryGeoJson);
    final line = RoutePolyline(points);
    state = state.copyWith(
      loading: false,
      name: d.name,
      start: d.start,
      destination: d.destination,
      via: d.via,
      stops: d.stops,
      target: PickTarget.via,
      road: RoadRoute(
        points: points,
        distanceMeters: line.lengthMeters,
        durationSeconds: 0,
      ),
    );
  }

  void setTarget(PickTarget target) => state = state.copyWith(target: target);

  void setName(String name) => state = state.copyWith(name: name);

  void renameStart(String name) {
    final s = state.start;
    if (s != null) state = state.copyWith(start: s.copyWith(name: name));
  }

  void renameDestination(String name) {
    final d = state.destination;
    if (d != null) {
      state = state.copyWith(destination: d.copyWith(name: name));
    }
  }

  /// Sets the point chosen by [PickTarget] and moves on to the next one.
  void pick(GeoPoint point) {
    switch (state.target) {
      case PickTarget.start:
        state = state.copyWith(
          start: PickedPlace(name: state.start?.name ?? 'Start', point: point),
          target: state.destination == null
              ? PickTarget.destination
              : PickTarget.via,
        );
      case PickTarget.destination:
        state = state.copyWith(
          destination: PickedPlace(
            name: state.destination?.name ?? 'Destination',
            point: point,
          ),
          target: PickTarget.via,
        );
      case PickTarget.via:
        if (!state.hasEnds) return;
        state = state.copyWith(via: _insertVia(point));
    }
    unawaited(recalculate());
  }

  /// Puts a new via point where it adds the least detour, so the order of
  /// taps does not matter.
  List<GeoPoint> _insertVia(GeoPoint point) {
    final pts = [state.start!.point, ...state.via, state.destination!.point];
    var bestIndex = 0;
    var bestCost = double.infinity;
    for (var i = 0; i < pts.length - 1; i++) {
      final cost =
          _dist(pts[i], point) +
          _dist(point, pts[i + 1]) -
          _dist(pts[i], pts[i + 1]);
      if (cost < bestCost) {
        bestCost = cost;
        bestIndex = i;
      }
    }
    return [...state.via]..insert(bestIndex, point);
  }

  static double _dist(GeoPoint a, GeoPoint b) {
    final dLat = a.latitude - b.latitude;
    final dLng = a.longitude - b.longitude;
    return dLat * dLat + dLng * dLng;
  }

  void removeVia(int index) {
    final via = [...state.via]..removeAt(index);
    state = state.copyWith(via: via);
    unawaited(recalculate());
  }

  /// Swaps start and destination for the return trip.
  void reverse() {
    final s = state.start, d = state.destination;
    if (s == null || d == null) return;
    state = state.copyWith(
      start: d,
      destination: s,
      via: state.via.reversed.toList(),
    );
    unawaited(recalculate());
  }

  /// Asks the road router for a route through the picked points.
  Future<void> recalculate() async {
    if (!state.hasEnds) return;
    final request = ++_routeRequest;
    state = state.copyWith(routing: true, clearRouteError: true);
    try {
      final road = await ref.read(roadRouterProvider).route([
        state.start!.point,
        ...state.via,
        state.destination!.point,
      ]);
      if (!ref.mounted || request != _routeRequest) return;
      state = state.copyWith(road: road, routing: false);
    } on RoadRouteException catch (e) {
      if (!ref.mounted || request != _routeRequest) return;
      state = state.copyWith(
        routing: false,
        clearRoad: true,
        routeError: e.message,
      );
    }
  }

  /// Saves the route and makes it the dashboard route. Returns its id, or
  /// null when it could not be saved.
  Future<String?> save() async {
    final road = state.road;
    if (!state.canSave || road == null) return null;
    if (await _hasOpenJourneyOn(state.routeId)) {
      state = state.copyWith(
        saveError: 'End the journey on this route before changing it.',
      );
      return null;
    }
    state = state.copyWith(saving: true, clearSaveError: true);
    try {
      final now = ref.read(clockProvider)();
      final draft = CustomRouteDraft(
        routeId: state.routeId,
        name: state.effectiveName,
        start: state.start!,
        destination: state.destination!,
        via: state.via,
        stops: state.stops,
      );
      await ref
          .read(customRouteStoreProvider)
          .save(draft, geometry: road.points, now: now);
      await ref
          .read(appDatabaseProvider)
          .setSetting(selectedRouteKey, state.routeId);
      ref
        ..invalidate(routesProvider)
        ..invalidate(selectedRouteIdProvider);
      if (ref.mounted) state = state.copyWith(saving: false);
      return state.routeId;
    } on Exception catch (e) {
      if (ref.mounted) {
        state = state.copyWith(saving: false, saveError: 'Not saved: $e');
      }
      return null;
    }
  }

  Future<bool> _hasOpenJourneyOn(String routeId) async {
    final open = await ref.read(journeyRepositoryProvider).openJourney();
    return open?.routeId == routeId;
  }
}

class StopEditorState {
  const StopEditorState({
    this.loading = true,
    this.route,
    this.stops = const [],
    this.error,
    this.saving = false,
  });

  final bool loading;
  final RoutePolyline? route;
  final List<CustomStop> stops;
  final String? error;
  final bool saving;

  StopEditorState copyWith({
    bool? loading,
    RoutePolyline? route,
    List<CustomStop>? stops,
    String? error,
    bool clearError = false,
    bool? saving,
  }) => StopEditorState(
    loading: loading ?? this.loading,
    route: route ?? this.route,
    stops: stops ?? this.stops,
    error: clearError ? null : (error ?? this.error),
    saving: saving ?? this.saving,
  );
}

/// Adds, changes and removes the stops of one driver route. Every change is
/// saved at once.
final stopEditorProvider = NotifierProvider.autoDispose
    .family<StopEditorController, StopEditorState, String>(
      StopEditorController.new,
    );

class StopEditorController extends Notifier<StopEditorState> {
  StopEditorController(this.routeId);
  final String routeId;

  @override
  StopEditorState build() {
    unawaited(_load());
    return const StopEditorState();
  }

  Future<void> _load() async {
    final stored = await ref.read(customRouteStoreProvider).load(routeId);
    if (!ref.mounted) return;
    if (stored == null) {
      state = state.copyWith(loading: false, error: 'Route not found.');
      return;
    }
    state = state.copyWith(
      loading: false,
      route: RoutePolyline(
        RouteGeometryCodec.parseGeoJson(stored.geometryGeoJson),
      ),
      stops: stored.draft.stops,
    );
  }

  /// How a tapped point relates to the route line.
  StopPositionCheck? check(GeoPoint point) {
    final route = state.route;
    if (route == null) return null;
    return StopPositionCheck.of(
      route,
      point,
      corridorMeters: CustomRouteFiles.stopCorridorMeters,
    );
  }

  /// A new stop at [point] with a numbered default name.
  CustomStop newStopAt(GeoPoint point) {
    final now = ref.read(clockProvider)();
    return CustomStop(
      id: 'stop_${now.microsecondsSinceEpoch}',
      name: 'Stop ${state.stops.length + 1}',
      category: StopCategory.fuelStation,
      point: point,
    );
  }

  Future<bool> upsert(CustomStop stop) {
    final stops = [...state.stops];
    final i = stops.indexWhere((s) => s.id == stop.id);
    if (i >= 0) {
      stops[i] = stop;
    } else {
      stops.add(stop);
    }
    return _save(stops);
  }

  Future<bool> remove(String stopId) =>
      _save(state.stops.where((s) => s.id != stopId).toList());

  Future<bool> _save(List<CustomStop> stops) async {
    final open = await ref.read(journeyRepositoryProvider).openJourney();
    if (open?.routeId == routeId) {
      state = state.copyWith(
        error: 'End the journey on this route before changing its stops.',
      );
      return false;
    }
    state = state.copyWith(saving: true, clearError: true);
    final saved = await ref
        .read(customRouteStoreProvider)
        .saveStops(routeId, stops, now: ref.read(clockProvider)());
    ref.invalidate(routesProvider);
    if (!ref.mounted) return saved != null;
    state = state.copyWith(
      saving: false,
      stops: saved?.stops ?? state.stops,
      error: saved == null ? 'Route not found.' : null,
    );
    return saved != null;
  }
}

/// Choosing and deleting routes from the route list.
final routeActionsProvider = Provider<RouteActions>(RouteActions.new);

class RouteActions {
  RouteActions(this._ref);
  final Ref _ref;

  /// Makes [routeId] the dashboard route. Returns why not, or null.
  Future<String?> select(String routeId) async {
    final open = await _ref.read(journeyRepositoryProvider).openJourney();
    if (open != null && open.routeId != routeId) {
      return 'A journey is still open on another route. End it first.';
    }
    await _ref.read(appDatabaseProvider).setSetting(selectedRouteKey, routeId);
    _ref.invalidate(selectedRouteIdProvider);
    return null;
  }

  /// Deletes a driver route and its offline map. Returns why not, or null.
  /// Past journeys on it stay in the history.
  Future<String?> delete(String routeId) async {
    final open = await _ref.read(journeyRepositoryProvider).openJourney();
    if (open?.routeId == routeId) {
      return 'End the journey on this route before deleting it.';
    }
    await _ref.read(customRouteStoreProvider).delete(routeId);
    final db = _ref.read(appDatabaseProvider);
    if (await db.setting(selectedRouteKey) == routeId) {
      await db.setSetting(selectedRouteKey, null);
    }
    try {
      await _ref.read(offlineMapServiceProvider).delete(routeId);
    } on Exception {
      // The map tiles can be removed later from the offline map screen.
    }
    _ref
      ..invalidate(routesProvider)
      ..invalidate(selectedRouteIdProvider);
    return null;
  }
}
