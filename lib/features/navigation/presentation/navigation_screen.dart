import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/gps/location_filter.dart';
import '../../../core/gps/location_fix.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/test_data_banner.dart';
import '../../route_map/presentation/map_providers.dart';
import '../../route_map/presentation/route_map_view.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../../route_stops/presentation/route_providers.dart';
import '../domain/driver_marker_for.dart';
import '../domain/navigation_tracker.dart';
import 'navigation_providers.dart';
import 'widgets/location_access_card.dart';

/// Route following: the driver's position on the route line, distance to the
/// next stop and to the destination, and off-route warnings. This is not
/// turn-by-turn navigation.
class NavigationScreen extends ConsumerWidget {
  const NavigationScreen({super.key, required this.routeId});
  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundle = ref.watch(routeByIdProvider(routeId));
    return switch (bundle) {
      AsyncData(:final value?) => _NavigationView(bundle: value),
      AsyncData() => const Scaffold(
        body: Center(child: Text('Route not found')),
      ),
      AsyncError(:final error) => Scaffold(body: Center(child: Text('$error'))),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

class _NavigationView extends ConsumerStatefulWidget {
  const _NavigationView({required this.bundle});
  final RouteBundle bundle;

  @override
  ConsumerState<_NavigationView> createState() => _NavigationViewState();
}

class _NavigationViewState extends ConsumerState<_NavigationView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(navigationControllerProvider(widget.bundle).notifier).start();
      }
    });
  }

  String _name(String stopId) =>
      widget.bundle.stops.firstWhere((s) => s.id == stopId).name;

  Future<void> _confirmEnd(
    BuildContext context,
    NavigationController controller,
    NavigationViewState state,
  ) async {
    final atDestination = state.snapshot.progress?.atDestination ?? false;
    if (state.journeyId == null) {
      await controller.stop();
      if (context.mounted) context.pop();
      return;
    }
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(atDestination ? 'Finish journey?' : 'End journey?'),
        content: Text(
          atDestination
              ? 'Stops not completed are marked cancelled.'
              : 'You have not reached the destination. Pause keeps the '
                    'journey so you can continue later; End cancels it.',
        ),
        actions: [
          if (!atDestination)
            TextButton(
              onPressed: () => Navigator.of(context).pop('pause'),
              child: const Text('Pause'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('end'),
            child: Text(atDestination ? 'Finish' : 'End journey'),
          ),
        ],
      ),
    );
    if (choice == null) return;
    if (choice == 'pause') {
      await controller.stop();
    } else {
      await controller.end(completed: atDestination);
    }
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = navigationControllerProvider(widget.bundle);
    ref.listen(provider.select((s) => s.alert), (previous, alert) {
      if (alert == null || alert.serial == previous?.serial) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${alert.title}\n${alert.body}'),
            duration: const Duration(seconds: 8),
          ),
        );
    });
    // Permission granted from this screen: read the cached position again.
    ref.listen(provider.select((s) => s.access), (previous, access) {
      if (access == LocationAccess.granted && previous != access) {
        ref.invalidate(lastKnownPositionProvider);
      }
    });
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final snap = state.snapshot;
    final progress = snap.progress;
    final renderMap = ref.watch(mapRenderingEnabledProvider);

    final access = state.access;
    final needsAccess = access != null && access != LocationAccess.granted;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.bundle.definition.name),
        actions: [
          TextButton(
            onPressed: () => _confirmEnd(context, controller, state),
            child: const Text('End'),
          ),
        ],
      ),
      body: needsAccess
          ? LocationAccessCard(
              access: access,
              onRetry: controller.start,
              onOpenSettings: controller.openSettings,
            )
          : Column(
              children: [
                if (widget.bundle.definition.testMode)
                  TestDataBanner(note: widget.bundle.definition.testModeNote),
                _Banner(state: state),
                if (state.notificationsAllowed == false)
                  const _InfoStrip(
                    'Notifications are blocked: stop alerts show only in '
                    'the app. Allow notifications in Android settings.',
                  ),
                if (state.batteryRestricted == true)
                  _StopActionCard(
                    title:
                        'Battery saver may stop tracking with the screen off.',
                    action: 'Fix',
                    onAction: controller.openBatterySettings,
                    secondary: 'Recheck',
                    onSecondary: controller.checkBattery,
                  ),
                if (state.passedMandatoryStopId case final id?)
                  _StopActionCard(
                    title: 'Mandatory stop passed: ${_name(id)}',
                    action: 'Skip stop',
                    onAction: () =>
                        controller.skipStop(id, reason: 'passed_mandatory'),
                    secondary: 'Not now',
                    onSecondary: controller.dismissPassedMandatory,
                  )
                else if (state.arrivedStopId case final id?)
                  _StopActionCard(
                    title: 'At ${_name(id)}',
                    action: 'Complete stop',
                    onAction: () => controller.completeStop(id),
                    secondary: 'Skip',
                    onSecondary: () =>
                        controller.skipStop(id, reason: 'driver_skipped'),
                  ),
                Expanded(
                  child: renderMap
                      ? RouteMapView(
                          bundle: widget.bundle,
                          driver: driverMarkerFor(
                            snap,
                            route: widget.bundle.polyline,
                            lastKnown: ref
                                .watch(lastKnownPositionProvider)
                                .value,
                            now: ref.watch(clockProvider)(),
                          ),
                          travelledMeters: progress?.chainageMeters,
                          followDriver: true,
                          rotateWithHeading: true,
                        )
                      : const ColoredBox(color: Color(0xFFE0E0E0)),
                ),
                _BottomPanel(snapshot: snap),
              ],
            ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.state});
  final NavigationViewState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snap = state.snapshot;
    final progress = snap.progress;
    final open = state.openUpcoming;
    final next = open.isEmpty ? null : open.first;

    final (
      Color bg,
      IconData icon,
      String title,
      String? detail,
    ) = switch (null) {
      _ when state.error != null => (
        theme.colorScheme.errorContainer,
        Icons.error_outline,
        'Navigation problem',
        state.error,
      ),
      _
          when snap.gps == GpsState.weak &&
              snap.lastRejection == FixRejection.inaccurate =>
        (
          Colors.amber.shade100,
          Icons.gps_not_fixed,
          'GPS too inaccurate',
          'Accuracy ±${snap.lastRawAccuracyMeters?.round() ?? '?'} m, needs '
              'better than 50 m. Go outdoors or near a window. Alerts pause '
              'until then.',
        ),
      _ when snap.gps == GpsState.weak => (
        Colors.amber.shade100,
        Icons.gps_off,
        'No GPS signal',
        'No position received. Indoors this is normal; go outdoors. '
            'Alerts pause until GPS returns.',
      ),
      _ when progress == null => (
        theme.colorScheme.surfaceContainerHighest,
        Icons.gps_not_fixed,
        'Finding your position…',
        'Keep the phone where it can see the sky.',
      ),
      _ when progress.isOffRoute => (
        theme.colorScheme.errorContainer,
        Icons.wrong_location,
        'Off route',
        '${Formatters.distance(progress.crossTrackMeters)} from the route. '
            'Return to the route line.',
      ),
      _ when progress.atDestination => (
        Colors.green.shade100,
        Icons.flag,
        'Destination reached',
        null,
      ),
      _ when next != null => (
        theme.colorScheme.primaryContainer,
        Icons.place,
        'Next stop: ${next.stop.name}',
        next.alongRouteMeters <= 0
            ? 'At the stop'
            : '${Formatters.distance(next.alongRouteMeters)} along the route',
      ),
      _ => (
        theme.colorScheme.primaryContainer,
        Icons.route,
        'On route',
        'No verified stops ahead.',
      ),
    };

    // Light status colours (amber, green) need dark text in dark mode too.
    final fg = bg.computeLuminance() > 0.5
        ? Colors.black87
        : theme.colorScheme.onSurface;
    return Material(
      color: bg,
      textStyle: TextStyle(color: fg),
      child: IconTheme(
        data: IconThemeData(color: fg),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Icon(icon, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(color: fg),
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                      ),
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

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({required this.snapshot});
  final NavigationSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = snapshot.progress;
    final fix = snapshot.lastFix;
    final speed = snapshot.speedMps;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _Figure(
                  label: 'To destination',
                  value: Formatters.distance(progress?.remainingMeters),
                ),
                _Figure(
                  label: 'Speed',
                  value: speed == null ? '—' : '${(speed * 3.6).round()} km/h',
                ),
                _Figure(
                  label: 'GPS accuracy',
                  value: fix == null ? '—' : '±${fix.accuracyMeters.round()} m',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Route following only: no turn-by-turn directions.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleLarge),
          Text(label, style: theme.textTheme.labelSmall),
        ],
      ),
    );
  }
}

class _InfoStrip extends StatelessWidget {
  const _InfoStrip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.amber.shade100,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Colors.black87),
      ),
    ),
  );
}

class _StopActionCard extends StatelessWidget {
  const _StopActionCard({
    required this.title,
    required this.action,
    required this.onAction,
    required this.secondary,
    required this.onSecondary,
  });

  final String title;
  final String action;
  final VoidCallback onAction;
  final String secondary;
  final VoidCallback onSecondary;

  /// The app theme gives filled buttons full width; inside a row they must
  /// size to their label.
  static final _compact = FilledButton.styleFrom(
    minimumSize: const Size(64, 40),
    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: onSecondary, child: Text(secondary)),
                const SizedBox(width: 8),
                FilledButton(
                  style: _compact,
                  onPressed: onAction,
                  child: Text(action),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
