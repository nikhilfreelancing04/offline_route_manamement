import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// Local journey database. Holds only data that changes during use; static
/// route and stop definitions stay in the JSON assets.
@DriftDatabase(
  tables: [
    Journeys,
    JourneyStops,
    NotificationEvents,
    StopEvents,
    PositionLog,
    OfflineRegions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file `driver_nav.sqlite`.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'driver_nav'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // At most one journey may be ACTIVE or PAUSED at a time.
      await customStatement(
        'CREATE UNIQUE INDEX journeys_single_open '
        "ON journeys ((1)) WHERE status IN ('ACTIVE', 'PAUSED')",
      );
      await customStatement(
        'CREATE INDEX position_log_journey_time '
        'ON position_log (journey_id, recorded_at)',
      );
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// The journey to restore on app start, if any.
  Future<JourneyRow?> openJourney() =>
      (select(journeys)..where(
            (j) => j.status.isIn([JourneyStatus.active, JourneyStatus.paused]),
          ))
          .getSingleOrNull();

  /// Records a stop notification exactly once. Returns false when an event of
  /// the same type already exists for this journey and stop, in which case
  /// the caller must not post a notification.
  Future<bool> tryRecordNotification(NotificationEventsCompanion event) async {
    final inserted = await into(notificationEvents)
        .insertReturningOrNull(event, mode: InsertMode.insertOrIgnore);
    return inserted != null;
  }

  /// Deletes position log rows older than [maxAge].
  Future<int> prunePositionLog(Duration maxAge, {DateTime? now}) {
    final cutoff = (now ?? DateTime.now()).subtract(maxAge);
    return (delete(
      positionLog,
    )..where((p) => p.recordedAt.isSmallerThanValue(cutoff))).go();
  }
}
