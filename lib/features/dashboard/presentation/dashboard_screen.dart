import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/test_data_banner.dart';
import '../../../core/gps/location_fix.dart';
import '../../journeys/presentation/journey_providers.dart';
import '../../navigation/presentation/navigation_providers.dart';
import '../../offline_maps/domain/offline_map_service.dart';
import '../../offline_maps/presentation/offline_map_providers.dart';
import '../../offline_maps/presentation/offline_map_screen.dart';
import '../../route_stops/domain/journey_readiness.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../../route_stops/presentation/route_providers.dart';
import '../../route_stops/presentation/widgets/route_load_error_view.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final route = ref.watch(primaryRouteProvider);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            AppLogo(size: 32),
            SizedBox(width: 12),
            Text('Driver Navigation'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'About',
            onPressed: () => showAppAbout(context),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: route.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => RouteLoadErrorView(error: e),
          data: (bundle) => bundle == null
              ? const RouteLoadErrorView(error: 'No routes configured')
              : _DashboardBody(bundle: bundle),
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.bundle});
  final RouteBundle bundle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readiness = ref.watch(journeyReadinessProvider(bundle));
    final theme = Theme.of(context);
    final def = bundle.definition;
    final open = switch (ref.watch(openJourneyProvider)) {
      AsyncData(:final value?) when value.routeId == def.routeId => value,
      _ => null,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (def.testMode) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TestDataBanner(note: def.testModeNote),
          ),
          const SizedBox(height: 8),
        ],
        Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => context.push('/route/${def.routeId}'),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          def.createdByDriver
                              ? 'Your route'
                              : (def.testMode ? 'Test route' : 'Company route'),
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 36),
                          visualDensity: VisualDensity.compact,
                        ),
                        onPressed: () => context.push('/routes'),
                        icon: const Icon(Icons.swap_horiz, size: 18),
                        label: const Text('Change'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(def.name, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 16),
                  _Endpoint(
                    icon: Icons.trip_origin,
                    label: 'Start',
                    value: def.origin.name,
                  ),
                  const SizedBox(height: 8),
                  _Endpoint(
                    icon: Icons.place,
                    label: 'Destination',
                    value: def.destination.name,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          label: 'Distance',
                          value: Formatters.distance(bundle.distanceMeters),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Stops',
                          value: '${bundle.stops.length}',
                          caption: def.createdByDriver
                              ? null
                              : def.testMode
                              ? '${bundle.verifiedStopCount} with test data'
                              : '${bundle.verifiedStopCount} verified',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatusTile(
                icon: Icons.map_outlined,
                label: 'Offline map',
                ok: switch (ref.watch(
                  offlineMapControllerProvider(def.routeId),
                )) {
                  AsyncData(:final value) => switch (value.state) {
                    OfflineMapState.ready => true,
                    OfflineMapState.failed || OfflineMapState.outdated => false,
                    _ => null,
                  },
                  _ => null,
                },
                value: switch (ref.watch(
                  offlineMapControllerProvider(def.routeId),
                )) {
                  AsyncData(:final value) => offlineMapStateLabel(value.state),
                  AsyncError() => 'Unknown',
                  _ => 'Checking…',
                },
                onTap: () => context.push('/route/${def.routeId}/offline-map'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatusTile(
                icon: Icons.gps_not_fixed,
                label: 'GPS',
                ok: switch (ref.watch(locationAccessProvider)) {
                  AsyncData(value: LocationAccess.granted) => true,
                  AsyncData() || AsyncError() => false,
                  _ => null,
                },
                value: switch (ref.watch(locationAccessProvider)) {
                  AsyncData(value: LocationAccess.granted) => 'Allowed',
                  AsyncData(value: LocationAccess.denied) => 'Tap to allow',
                  AsyncData(value: LocationAccess.deniedForever) =>
                    'Blocked: tap',
                  AsyncData(value: LocationAccess.serviceDisabled) =>
                    'Location off',
                  AsyncData(value: LocationAccess.approximateOnly) =>
                    'Precise needed',
                  AsyncError() => 'Unavailable',
                  _ => 'Checking…',
                },
                onTap: () async {
                  await context.push('/gps-check');
                  ref.invalidate(locationAccessProvider);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (open != null) ...[
          Card(
            color: theme.colorScheme.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.navigation),
              title: const Text('Journey in progress'),
              subtitle: Text(
                'Started ${Formatters.dateTime(open.startedAt)} · '
                '${Formatters.distance(open.distanceTravelledM)} driven',
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        // Only what still blocks the journey; nothing when all is well.
        if (!readiness.canStartJourney) ...[
          _ReadinessCard(readiness: readiness),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 4),
        FilledButton.icon(
          onPressed: readiness.canStartJourney
              ? () => context.push('/route/${def.routeId}/navigate')
              : null,
          icon: const Icon(Icons.navigation),
          label: Text(open != null ? 'Resume journey' : 'Start journey'),
        ),
        if (!readiness.canStartJourney)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Fix the items above to start the journey.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 20),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _ActionTile(
                icon: Icons.list_alt,
                title: 'Route details',
                subtitle: 'Stops and the route map',
                onTap: () => context.push('/route/${def.routeId}'),
              ),
              if (def.createdByDriver) ...[
                _ActionTile(
                  icon: Icons.add_location_alt_outlined,
                  title: 'Add or edit stops',
                  subtitle: 'Tap the map to place stops',
                  onTap: () => context.push('/route/${def.routeId}/stops'),
                ),
                _ActionTile(
                  icon: Icons.edit_road,
                  title: 'Edit this route',
                  subtitle: 'Change the start, destination or roads',
                  onTap: () => context.push('/route/${def.routeId}/edit'),
                ),
              ],
              _ActionTile(
                icon: Icons.add_road,
                title: 'Create a new route',
                subtitle: 'Pick the start and destination on the map',
                onTap: () => context.push('/routes/new'),
              ),
              _ActionTile(
                icon: Icons.history,
                title: 'Journey history',
                onTap: () => context.push('/journeys'),
                last: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.last = false,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: scheme.primaryContainer,
            child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
          ),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle!),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
        if (!last) const Divider(height: 1, indent: 72),
      ],
    );
  }
}

class _Endpoint extends StatelessWidget {
  const _Endpoint({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.labelMedium),
              Text(value, style: theme.textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, this.caption});
  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium),
        Text(value, style: theme.textTheme.headlineMedium),
        if (caption != null) Text(caption!, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.ok,
  });
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  /// Green when fine, red when it needs the driver, neutral when unknown.
  final bool? ok;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                ok == true ? Icons.check_circle : icon,
                color: switch (ok) {
                  true => Colors.green.shade700,
                  false => theme.colorScheme.error,
                  null => theme.colorScheme.onSurfaceVariant,
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.labelMedium),
                    Text(value, style: theme.textTheme.titleSmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadinessCard extends StatelessWidget {
  const _ReadinessCard({required this.readiness});
  final JourneyReadiness readiness;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Before you can start',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  _ReadyBadge(blockers: readiness.blockers.length),
                ],
              ),
            ),
            for (final item in readiness.items.where((i) => !i.passed))
              ListTile(
                dense: true,
                leading: Icon(
                  item.passed ? Icons.check_circle : Icons.error_outline,
                  color: item.passed
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                ),
                title: Text(item.check.label),
                subtitle: item.detail == null ? null : Text(item.detail!),
              ),
          ],
        ),
      ),
    );
  }
}

class _ReadyBadge extends StatelessWidget {
  const _ReadyBadge({required this.blockers});
  final int blockers;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ready = blockers == 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ready ? Colors.green.shade100 : scheme.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          ready ? 'Ready' : '$blockers to fix',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: ready ? Colors.green.shade900 : scheme.onErrorContainer,
          ),
        ),
      ),
    );
  }
}
