import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/asset_route_config_source.dart';
import '../data/route_repository.dart';
import '../domain/journey_readiness.dart';
import '../domain/route_bundle.dart';

final routeConfigSourceProvider = Provider<RouteConfigSource>(
  (ref) => AssetRouteConfigSource(),
);

final routeRepositoryProvider = Provider<RouteRepository>(
  (ref) => RouteRepository(ref.watch(routeConfigSourceProvider)),
);

/// All routes listed in `assets/data/routes/index.json`.
final routesProvider = FutureProvider<RouteLoadResult>(
  (ref) => ref.watch(routeRepositoryProvider).loadAll(),
);

/// V1 ships one route; this is the first route in the index.
final primaryRouteProvider = FutureProvider<RouteBundle?>((ref) async {
  final result = await ref.watch(routesProvider.future);
  return result.routes.isEmpty ? null : result.routes.first;
});

final routeByIdProvider = FutureProvider.family<RouteBundle?, String>((
  ref,
  routeId,
) async {
  final result = await ref.watch(routesProvider.future);
  for (final r in result.routes) {
    if (r.definition.routeId == routeId) return r;
  }
  return null;
});

final journeyReadinessProvider = Provider.family<JourneyReadiness, RouteBundle>(
  (ref, bundle) => JourneyReadiness.evaluate(bundle),
);
