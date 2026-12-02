import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:driver_navigation_app/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 1, 1, 8);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  JourneysCompanion journey(String id, String status) =>
      JourneysCompanion.insert(
        id: id,
        routeId: 'r',
        routeVersion: '1',
        stopsVersion: '1',
        status: status,
        startedAt: now,
      );

  NotificationEventsCompanion approach(String eventId, String stopId) =>
      NotificationEventsCompanion.insert(
        id: eventId,
        journeyId: 'j1',
        routeId: 'r',
        stopId: Value(stopId),
        type: NotificationEventType.approach,
        title: 'Upcoming Route Stop',
        body: 'About 1 km away',
        createdAt: now,
      );

  test('only one journey can be open at a time', () async {
    await db.into(db.journeys).insert(journey('j1', JourneyStatus.active));
    await expectLater(
      db.into(db.journeys).insert(journey('j2', JourneyStatus.paused)),
      throwsA(isA<SqliteException>()),
    );
    // Finished journeys do not count.
    await db.into(db.journeys).insert(journey('j3', JourneyStatus.completed));
    expect((await db.openJourney())?.id, 'j1');
  });

  test(
    'a stop approach notification is recorded only once per journey',
    () async {
      await db.into(db.journeys).insert(journey('j1', JourneyStatus.active));
      expect(await db.tryRecordNotification(approach('e1', 's1')), isTrue);
      expect(await db.tryRecordNotification(approach('e2', 's1')), isFalse);
      expect(await db.tryRecordNotification(approach('e3', 's2')), isTrue);
      expect(await db.select(db.notificationEvents).get(), hasLength(2));
    },
  );

  test('invalid stop state is rejected by the schema', () async {
    await db.into(db.journeys).insert(journey('j1', JourneyStatus.active));
    await expectLater(
      db
          .into(db.journeyStops)
          .insert(
            JourneyStopsCompanion.insert(
              journeyId: 'j1',
              stopId: 's1',
              sequence: 1,
              stopChainageM: 100,
              state: 'MAYBE',
              updatedAt: now,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('every status constant is accepted by its CHECK constraint', () async {
    for (final (i, status) in JourneyStatus.all.indexed) {
      // Only one open journey is allowed, so close each before the next.
      await db.into(db.journeys).insert(journey('j$i', status));
      await (db.update(db.journeys)..where((j) => j.id.equals('j$i'))).write(
        const JourneysCompanion(status: Value(JourneyStatus.completed)),
      );
    }
    for (final (i, state) in StopState.all.indexed) {
      await db
          .into(db.journeyStops)
          .insert(
            JourneyStopsCompanion.insert(
              journeyId: 'j0',
              stopId: 's$i',
              sequence: i + 1,
              stopChainageM: 0,
              state: state,
              updatedAt: now,
            ),
          );
    }
    expect(await db.select(db.journeyStops).get(), hasLength(6));
  });

  test('old position log rows are pruned', () async {
    await db.into(db.journeys).insert(journey('j1', JourneyStatus.active));
    for (final age in [40, 10]) {
      await db
          .into(db.positionLog)
          .insert(
            PositionLogCompanion.insert(
              journeyId: 'j1',
              latitude: 20,
              longitude: 78,
              accuracyM: 5,
              recordedAt: now.subtract(Duration(days: age)),
              accepted: true,
            ),
          );
    }
    final removed = await db.prunePositionLog(
      const Duration(days: 30),
      now: now,
    );
    expect(removed, 1);
    expect(await db.select(db.positionLog).get(), hasLength(1));
  });
}
