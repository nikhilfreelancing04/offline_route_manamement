import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/formatters.dart';
import 'journey_providers.dart';

/// Past and open journeys stored on this phone.
class JourneyHistoryScreen extends ConsumerWidget {
  const JourneyHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(journeyHistoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Journey history')),
      body: switch (history) {
        AsyncData(value: final list) when list.isEmpty => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No journeys yet. Journeys appear here once started.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        AsyncData(value: final list) => ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: list.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final s = list[i];
            final j = s.journey;
            return ListTile(
              leading: Icon(journeyStatusIcon(j.status)),
              title: Text(Formatters.dateTime(j.startedAt)),
              subtitle: Text(
                '${journeyStatusLabel(j.status)} · '
                '${Formatters.distance(j.distanceTravelledM)} driven · '
                '${s.completedStops}/${s.totalStops} stops completed'
                '${s.skippedStops > 0 ? ', ${s.skippedStops} skipped' : ''}',
              ),
              onTap: () => context.push('/journeys/${j.id}'),
            );
          },
        ),
        AsyncError(:final error) => Center(
          child: Text('Could not read journeys: $error'),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Stop timeline and alert log of one journey.
class JourneyDetailScreen extends ConsumerWidget {
  const JourneyDetailScreen({super.key, required this.journeyId});
  final String journeyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(journeyDetailProvider(journeyId));
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Journey')),
      body: switch (detail) {
        AsyncData(value: final d?) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      journeyStatusLabel(d.journey.status),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Route: ${d.journey.routeId} v${d.journey.routeVersion}',
                    ),
                    Text('Started ${Formatters.dateTime(d.journey.startedAt)}'),
                    if (d.journey.endedAt != null)
                      Text('Ended ${Formatters.dateTime(d.journey.endedAt!)}'),
                    Text(
                      '${Formatters.distance(d.journey.distanceTravelledM)} '
                      'driven · ${d.positions} positions logged',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('Stops', style: theme.textTheme.titleSmall),
            for (final s in d.stops)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${s.sequence}. ${s.stopId}'),
                subtitle: Text(
                  [
                    stopStateLabel(s.state),
                    if (s.notifiedAt != null)
                      'alerted ${Formatters.time(s.notifiedAt!)}',
                    if (s.arrivedAt != null)
                      'arrived ${Formatters.time(s.arrivedAt!)}',
                    if (s.completedAt != null)
                      'done ${Formatters.time(s.completedAt!)}',
                    if (s.skippedReason != null) 'reason: ${s.skippedReason}',
                  ].join(' · '),
                ),
              ),
            const SizedBox(height: 12),
            Text('Alerts', style: theme.textTheme.titleSmall),
            if (d.notifications.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('No alerts were raised.'),
              ),
            for (final n in d.notifications)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.notifications_outlined),
                title: Text(n.title),
                subtitle: Text('${Formatters.time(n.createdAt)} · ${n.body}'),
              ),
          ],
        ),
        AsyncData() => const Center(child: Text('Journey not found')),
        AsyncError(:final error) => Center(child: Text('$error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

String journeyStatusLabel(String status) => switch (status) {
  JourneyStatus.active => 'In progress',
  JourneyStatus.paused => 'Paused',
  JourneyStatus.completed => 'Completed',
  JourneyStatus.cancelled => 'Ended early',
  _ => status,
};

IconData journeyStatusIcon(String status) => switch (status) {
  JourneyStatus.completed => Icons.flag,
  JourneyStatus.cancelled => Icons.cancel_outlined,
  _ => Icons.navigation,
};

String stopStateLabel(String state) => switch (state) {
  StopState.pending => 'Not reached',
  StopState.notified => 'Alerted',
  StopState.arrived => 'Arrived',
  StopState.completed => 'Completed',
  StopState.skipped => 'Skipped',
  StopState.cancelled => 'Cancelled',
  _ => state,
};
