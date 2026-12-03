import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/gps/location_filter.dart';
import '../../../core/gps/location_fix.dart';
import 'navigation_providers.dart';
import 'widgets/location_access_card.dart';

/// Checks location permission and GPS quality before a journey.
class GpsCheckScreen extends ConsumerStatefulWidget {
  const GpsCheckScreen({super.key});

  @override
  ConsumerState<GpsCheckScreen> createState() => _GpsCheckScreenState();
}

class _GpsCheckScreenState extends ConsumerState<GpsCheckScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(gpsCheckProvider.notifier).start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gpsCheckProvider);
    final controller = ref.read(gpsCheckProvider.notifier);
    final theme = Theme.of(context);
    final access = state.access;
    final fix = state.lastFix;

    return Scaffold(
      appBar: AppBar(title: const Text('GPS check')),
      body: access == null
          ? const Center(child: CircularProgressIndicator())
          : access != LocationAccess.granted
          ? LocationAccessCard(
              access: access,
              onRetry: controller.start,
              onOpenSettings: controller.openSettings,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: Icon(
                      fix == null
                          ? Icons.gps_not_fixed
                          : (state.lastRejection == null
                                ? Icons.gps_fixed
                                : Icons.gps_not_fixed),
                      color: fix != null && state.lastRejection == null
                          ? Colors.green.shade700
                          : null,
                    ),
                    title: Text(_headline(state)),
                    subtitle: Text(
                      fix == null
                          ? 'Waiting for the first position. Outdoors this '
                                'usually takes under a minute.'
                          : 'Accuracy ±${fix.accuracyMeters.round()} m · '
                                '${state.fixCount} positions received',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Route following needs accuracy better than 50 m. Your '
                  'position stays on this phone.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                const _BackgroundTile(),
              ],
            ),
    );
  }

  static String _headline(GpsCheckState s) {
    if (s.lastFix == null) return 'Searching for GPS…';
    return switch (s.lastRejection) {
      null => 'GPS ready',
      FixRejection.inaccurate => 'GPS too inaccurate',
      FixRejection.mocked => 'Mock location detected',
      FixRejection.stale => 'GPS positions are delayed',
      FixRejection.impossibleJump => 'GPS position jumped',
    };
  }
}

/// Whether Android lets tracking run with the screen off. Here rather than
/// on the journey screen, so it never distracts while driving.
class _BackgroundTile extends ConsumerWidget {
  const _BackgroundTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = ref.watch(backgroundAllowedProvider).value;
    return Card(
      child: ListTile(
        leading: Icon(
          allowed == false ? Icons.battery_alert : Icons.battery_full,
        ),
        title: const Text('Background tracking'),
        subtitle: Text(switch (allowed) {
          true => 'Allowed: tracking continues with the screen off.',
          false =>
            'Battery saver may pause tracking with the screen off. On '
                'Xiaomi phones also turn on Autostart for this app.',
          null => 'Checking…',
        }),
        trailing: allowed == false
            ? TextButton(
                onPressed: () async {
                  await ref.read(devicePowerProvider).requestExemption();
                  ref.invalidate(backgroundAllowedProvider);
                },
                child: const Text('Allow'),
              )
            : null,
      ),
    );
  }
}
