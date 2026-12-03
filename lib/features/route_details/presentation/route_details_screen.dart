import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error_handling/config_issue.dart';
import '../../../core/utils/formatters.dart';
import '../../route_map/presentation/map_providers.dart';
import '../../route_map/presentation/route_map_view.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../../route_stops/domain/route_stop.dart';
import '../../route_stops/presentation/route_providers.dart';
import '../../route_stops/presentation/widgets/route_load_error_view.dart';

class RouteDetailsScreen extends ConsumerWidget {
  const RouteDetailsScreen({super.key, required this.routeId});
  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = ref.watch(routeByIdProvider(routeId));
    return Scaffold(
      appBar: AppBar(title: const Text('Route details')),
      body: route.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => RouteLoadErrorView(error: e),
        data: (bundle) => bundle == null
            ? RouteLoadErrorView(error: 'Route "$routeId" not found')
            : _RouteDetailsBody(bundle: bundle),
      ),
    );
  }
}

class _RouteDetailsBody extends StatelessWidget {
  const _RouteDetailsBody({required this.bundle});
  final RouteBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final def = bundle.definition;
    final gaps = bundle.distanceFromPreviousStop;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(def.name, style: theme.textTheme.headlineSmall),
        if (def.description != null) ...[
          const SizedBox(height: 4),
          Text(def.description!, style: theme.textTheme.bodyMedium),
        ],
        const SizedBox(height: 4),
        Text(
          'Version ${def.routeVersion} · ${Formatters.distance(bundle.distanceMeters)}',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        _MapPreview(bundle: bundle),
        const SizedBox(height: 20),
        Text('Stops', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        _TimelineRow(
          icon: Icons.trip_origin,
          title: def.origin.name,
          subtitle: 'Start',
        ),
        for (final stop in bundle.stops)
          _StopRow(
            stop: stop,
            placement: bundle.placements[stop.id],
            distanceFromPrevious: gaps[stop.id],
          ),
        _TimelineRow(
          icon: Icons.place,
          title: def.destination.name,
          subtitle: 'Destination',
        ),
        if (bundle.issues.isNotEmpty) ...[
          const SizedBox(height: 20),
          _IssuesCard(issues: bundle.issues),
        ],
      ],
    );
  }
}

/// Map preview. Tapping opens the full-screen interactive map.
class _MapPreview extends ConsumerWidget {
  const _MapPreview({required this.bundle});
  final RouteBundle bundle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final showMap = ref.watch(mapRenderingEnabledProvider);
    final caption = bundle.hasGeometry
        ? 'Tap to open the full map'
        : 'Route line not supplied yet. Tap to open the map.';
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 220,
        child: Stack(
          children: [
            Positioned.fill(
              child: showMap
                  ? IgnorePointer(
                      child: RouteMapView(bundle: bundle, interactive: false),
                    )
                  : ColoredBox(
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
            ),
            Positioned(
              left: 8,
              bottom: 8,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Text(caption, style: theme.textTheme.bodySmall),
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () =>
                      context.push('/route/${bundle.definition.routeId}/map'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.stop,
    required this.placement,
    required this.distanceFromPrevious,
  });

  final RouteStop stop;
  final StopPlacement? placement;
  final double? distanceFromPrevious;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = <String>[
      stop.category.label,
      if (stop.mandatory) 'Mandatory' else 'Optional',
      if (distanceFromPrevious != null)
        '${Formatters.distance(distanceFromPrevious)} from previous',
      if (placement != null && !placement!.onCorridor) 'Off route corridor',
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 16,
        child: Text(stop.sequence?.toString() ?? '–'),
      ),
      title: Text(stop.name),
      subtitle: Text(details.join(' · ')),
      trailing: stop.isVerified && stop.isNavigable
          ? Icon(Icons.verified, color: theme.colorScheme.primary)
          : Chip(
              label: Text(switch (stop.verificationStatus) {
                VerificationStatus.mapSourced => 'Map data',
                VerificationStatus.driverPlaced => 'Your stop',
                _ => 'Unverified',
              }),
              visualDensity: VisualDensity.compact,
              side: BorderSide(
                color:
                    stop.verificationStatus == VerificationStatus.driverPlaced
                    ? theme.colorScheme.outline
                    : theme.colorScheme.error,
              ),
            ),
    );
  }
}

class _IssuesCard extends StatelessWidget {
  const _IssuesCard({required this.issues});
  final List<ConfigIssue> issues;

  @override
  Widget build(BuildContext context) {
    final errors = issues.where((i) => i.isError).length;
    final warnings = issues.length - errors;
    return Card(
      child: ExpansionTile(
        shape: const Border(),
        title: Text('Data checks: $errors error(s), $warnings warning(s)'),
        children: [
          for (final i in issues)
            ListTile(
              dense: true,
              leading: Icon(
                i.isError ? Icons.error_outline : Icons.info_outline,
              ),
              title: Text(i.message),
              subtitle: Text(i.path.isEmpty ? i.file : '${i.file} → ${i.path}'),
            ),
        ],
      ),
    );
  }
}
