import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/offline_map_service.dart';
import 'offline_map_providers.dart';

/// Download, check and delete the offline map of one route.
class OfflineMapScreen extends ConsumerWidget {
  const OfflineMapScreen({super.key, required this.routeId});
  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(offlineMapControllerProvider(routeId));
    return Scaffold(
      appBar: AppBar(title: const Text('Offline map')),
      body: status.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load the offline map status.\n$e'),
          ),
        ),
        data: (s) => _OfflineMapBody(routeId: routeId, status: s),
      ),
    );
  }
}

class _OfflineMapBody extends ConsumerWidget {
  const _OfflineMapBody({required this.routeId, required this.status});
  final String routeId;
  final OfflineMapStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final controller = ref.read(offlineMapControllerProvider(routeId).notifier);
    final plan = status.plan;
    final downloading = status.state == OfflineMapState.downloading;
    final canDownload =
        plan != null &&
        !downloading &&
        status.state != OfflineMapState.ready &&
        status.state != OfflineMapState.unavailable;
    final hasData =
        status.downloadedBytes > 0 ||
        status.completedRegions > 0 ||
        status.state == OfflineMapState.outdated;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _icon(status.state),
                      color: _color(theme, status.state),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        offlineMapStateLabel(status.state),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                if (plan != null) ...[
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: status.progress.clamp(0, 1).toDouble(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(status.progress * 100).toStringAsFixed(0)}% · '
                    '${status.completedRegions} of ${status.totalRegions} areas · '
                    '${formatBytes(status.downloadedBytes)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                if (status.stalled) ...[
                  const SizedBox(height: 12),
                  Text(
                    'No progress for a while. Check the internet connection; '
                    'the download continues when it is back.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                if (status.message != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    status.message!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: status.state == OfflineMapState.failed
                          ? theme.colorScheme.error
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (plan != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Download size', style: theme.textTheme.labelMedium),
                  Text(
                    'About ${formatBytes(plan.estimatedBytes)} '
                    '(${plan.tileCount} tiles in ${plan.regions.length} areas)',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Covers the whole route at overview zoom and a corridor '
                    'along the route at street zoom. Use Wi-Fi if you can.',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        if (downloading)
          FilledButton.tonalIcon(
            onPressed: controller.cancel,
            icon: const Icon(Icons.pause),
            label: const Text('Stop download'),
          )
        else
          FilledButton.icon(
            onPressed: canDownload ? controller.download : null,
            icon: const Icon(Icons.download),
            label: Text(
              status.state == OfflineMapState.partial ||
                      status.state == OfflineMapState.failed
                  ? 'Continue download'
                  : status.state == OfflineMapState.outdated
                  ? 'Download new version'
                  : 'Download offline map',
            ),
          ),
        if (hasData && !downloading) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () => _confirmDelete(context, controller),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete offline map'),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    OfflineMapController controller,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete offline map?'),
        content: const Text(
          'The map for this route will need internet again until it is '
          'downloaded again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) await controller.deleteDownload();
  }

  static IconData _icon(OfflineMapState s) => switch (s) {
    OfflineMapState.ready => Icons.offline_pin,
    OfflineMapState.downloading => Icons.downloading,
    OfflineMapState.failed => Icons.error_outline,
    OfflineMapState.unavailable => Icons.block,
    _ => Icons.map_outlined,
  };

  static Color? _color(ThemeData t, OfflineMapState s) => switch (s) {
    OfflineMapState.ready => Colors.green.shade700,
    OfflineMapState.failed => t.colorScheme.error,
    _ => t.colorScheme.onSurfaceVariant,
  };
}

/// Short label for an offline map state, shared with the dashboard.
String offlineMapStateLabel(OfflineMapState s) => switch (s) {
  OfflineMapState.unavailable => 'Not available yet',
  OfflineMapState.notDownloaded => 'Not downloaded',
  OfflineMapState.downloading => 'Downloading…',
  OfflineMapState.partial => 'Partly downloaded',
  OfflineMapState.outdated => 'Update needed',
  OfflineMapState.ready => 'Ready offline',
  OfflineMapState.failed => 'Download failed',
};

String formatBytes(int bytes) {
  if (bytes < 1024 * 1024) return '${(bytes / 1024).ceil()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
