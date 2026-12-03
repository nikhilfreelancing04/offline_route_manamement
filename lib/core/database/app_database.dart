import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// Local database: journeys, offline map regions, routes the driver created
/// on the phone and small settings. Company routes stay in the JSON assets.
@DriftDatabase(
  tables: [
    Journeys,
    JourneyStops,
    NotificationEvents,
    StopEvents,
    PositionLog,
    OfflineRegions,
    CustomRoutes,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file `driver_nav.sqlite`.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'driver_nav'));

  @override
  int get schemaVersion => 2;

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
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(customRoutes);
        await m.createTable(appSettings);
      }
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

  Future<String?> setting(String key) async => (await (select(
    appSettings,
  )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setSetting(String key, String? value) async {
    if (value == null) {
      await (delete(appSettings)..where((s) => s.key.equals(key))).go();
    } else {
      await into(appSettings).insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: key, value: value),
      );
    }
  }

  /// Deletes position log rows older than [maxAge].
  Future<int> prunePositionLog(Duration maxAge, {DateTime? now}) {
    final cutoff = (now ?? DateTime.now()).subtract(maxAge);
    return (delete(
      positionLog,
    )..where((p) => p.recordedAt.isSmallerThanValue(cutoff))).go();
  }
}
