import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../custom_routes/data/custom_route_files.dart';
import '../../custom_routes/data/custom_route_store.dart';
import '../../journeys/presentation/journey_providers.dart';
import '../data/asset_route_config_source.dart';
import '../data/route_repository.dart';
import '../domain/journey_readiness.dart';
import '../domain/route_bundle.dart';

/// Bundled (company) route files under `assets/data/`.
final routeConfigSourceProvider = Provider<RouteConfigSource>(
  (ref) => AssetRouteConfigSource(),
);

/// Routes the driver created on the phone.
final customRouteStoreProvider = Provider<CustomRouteStore>(
  (ref) => CustomRouteStore(ref.watch(appDatabaseProvider)),
);

/// Bundled files plus the driver's routes, served as the same files.
final combinedRouteSourceProvider = Provider<RouteConfigSource>(
  (ref) => CombinedRouteConfigSource(
    ref.watch(routeConfigSourceProvider),
    ref.watch(customRouteStoreProvider),
  ),
);

final routeRepositoryProvider = Provider<RouteRepository>(
  (ref) => RouteRepository(ref.watch(combinedRouteSourceProvider)),
);

/// Company routes listed in `assets/data/routes/index.json`, then the
/// driver's own routes, oldest first.
final routesProvider = FutureProvider<RouteLoadResult>((ref) async {
  final repo = ref.watch(routeRepositoryProvider);
  final bundled = await repo.loadAll();
  final routes = [...bundled.routes];
  final failures = [...bundled.failures];
  for (final id in await ref.watch(customRouteStoreProvider).routeIds()) {
    final result = await repo.loadRoute(CustomRouteFiles.routeFile(id));
    if (result.bundle != null) {
      routes.add(result.bundle!);
    } else {
      failures.addAll(result.issues);
    }
  }
  return RouteLoadResult(routes, failures);
});

/// Settings key for the route shown on the dashboard.
const String selectedRouteKey = 'selected_route_id';

/// The route id the driver picked, or null for the default.
final selectedRouteIdProvider = FutureProvider<String?>(
  (ref) => ref.watch(appDatabaseProvider).setting(selectedRouteKey),
);

/// The route on the dashboard: the one with an open journey, else the
/// driver's pick, else the first route.
final primaryRouteProvider = FutureProvider<RouteBundle?>((ref) async {
  final result = await ref.watch(routesProvider.future);
  if (result.routes.isEmpty) return null;
  final open = await ref.watch(openJourneyProvider.future);
  final selected = await ref.watch(selectedRouteIdProvider.future);
  RouteBundle? byId(String? id) {
    if (id == null) return null;
    for (final r in result.routes) {
      if (r.definition.routeId == id) return r;
    }
    return null;
  }

  return byId(open?.routeId) ?? byId(selected) ?? result.routes.first;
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
