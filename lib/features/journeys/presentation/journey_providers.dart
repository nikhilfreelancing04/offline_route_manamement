import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../proximity_alerts/data/local_stop_notifier.dart';
import '../../proximity_alerts/domain/stop_notifier.dart';
import '../data/journey_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final journeyRepositoryProvider = Provider<JourneyRepository>(
  (ref) => JourneyRepository(ref.watch(appDatabaseProvider)),
);

final stopNotifierProvider = Provider<StopNotifier>(
  (ref) => LocalStopNotifier(),
);

/// The journey still open (active or paused), shown on the dashboard.
final openJourneyProvider = FutureProvider.autoDispose<JourneyRow?>(
  (ref) => ref.watch(journeyRepositoryProvider).openJourney(),
);

final journeyHistoryProvider = FutureProvider.autoDispose<List<JourneySummary>>(
  (ref) => ref.watch(journeyRepositoryProvider).history(),
);

class JourneyDetail {
  const JourneyDetail({
    required this.journey,
    required this.stops,
    required this.events,
    required this.notifications,
    required this.positions,
  });
  final JourneyRow journey;
  final List<JourneyStopRow> stops;
  final List<StopEventRow> events;
  final List<NotificationEventRow> notifications;
  final int positions;
}

final journeyDetailProvider = FutureProvider.autoDispose
    .family<JourneyDetail?, String>((ref, id) async {
      final repo = ref.watch(journeyRepositoryProvider);
      final journey = await repo.journey(id);
      if (journey == null) return null;
      return JourneyDetail(
        journey: journey,
        stops: await repo.stops(id),
        events: await repo.stopEvents(id),
        notifications: await repo.notifications(id),
        positions: await repo.positionCount(id),
      );
    });
