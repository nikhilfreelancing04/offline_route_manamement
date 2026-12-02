import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../navigation/presentation/navigation_providers.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../../route_stops/domain/route_stop.dart';
import '../../route_stops/presentation/route_providers.dart';
import '../../route_stops/presentation/widgets/route_load_error_view.dart';
import '../domain/driver_marker.dart';
import '../domain/route_map_data.dart';
import 'map_providers.dart';
import 'route_map_view.dart';

/// Full-screen, interactive route map.
class RouteMapScreen extends ConsumerWidget {
  const RouteMapScreen({super.key, required this.routeId});
  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = ref.watch(routeByIdProvider(routeId));
    return Scaffold(
      appBar: AppBar(title: const Text('Route map')),
      body: route.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => RouteLoadErrorView(error: e),
        data: (bundle) => bundle == null
            ? RouteLoadErrorView(error: 'Route "$routeId" not found')
            : Stack(
                children: [
                  Positioned.fill(
                    child: ref.watch(mapRenderingEnabledProvider)
                        ? RouteMapView(
                            bundle: bundle,
                            driver: _driverMarker(ref),
                            // Keeps the route start clear of the legend.
                            fitTopInset: 110,
                          )
                        : const SizedBox.shrink(),
                  ),
                  Positioned(
                    left: 12,
                    right: 12,
                    top: 12,
                    child: RouteMapStatusBanner(bundle: bundle),
                  ),
                ],
              ),
      ),
    );
  }

  /// Live position when there is one, otherwise the phone's last known
  /// position in grey.
  DriverMarker? _driverMarker(WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    if (ref.watch(livePositionProvider).value case final fix?) {
      return DriverMarker.fromFix(fix, now: now);
    }
    if (ref.watch(lastKnownPositionProvider).value case final fix?) {
      return DriverMarker.fromFix(fix, now: now, lastKnown: true);
    }
    return null;
  }
}

/// Explains what the map can and cannot show yet.
class RouteMapStatusBanner extends StatelessWidget {
  const RouteMapStatusBanner({super.key, required this.bundle});
  final RouteBundle bundle;

  @override
  Widget build(BuildContext context) {
    final data = RouteMapData.fromBundle(bundle);
    final theme = Theme.of(context);
    final missingStops = bundle.stops.length - data.placedStopCount;
    final lines = <String>[
      if (!data.hasGeometry) 'Route line not supplied yet.',
      if (missingStops > 0) '$missingStops stop(s) have no coordinates yet.',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lines.isNotEmpty)
              Text(lines.join(' '), style: theme.textTheme.bodyMedium),
            if (lines.isNotEmpty) const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                for (final c in StopCategory.values)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 5,
                        backgroundColor: stopCategoryColor(c),
                      ),
                      const SizedBox(width: 4),
                      Text(c.label, style: theme.textTheme.bodySmall),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
