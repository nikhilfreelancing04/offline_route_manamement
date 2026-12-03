import 'package:drift/drift.dart';

/// Status values are stored as text so the database stays readable when
/// inspected with any SQLite tool. CHECK constraints must be string literals
/// for drift's code generator; keep them in sync with these constants.
abstract final class JourneyStatus {
  static const active = 'ACTIVE';
  static const paused = 'PAUSED';
  static const completed = 'COMPLETED';
  static const cancelled = 'CANCELLED';
  static const all = [active, paused, completed, cancelled];
}

abstract final class StopState {
  static const pending = 'PENDING';
  static const notified = 'NOTIFIED';
  static const arrived = 'ARRIVED';
  static const completed = 'COMPLETED';
  static const skipped = 'SKIPPED';
  static const cancelled = 'CANCELLED';
  static const all = [
    pending,
    notified,
    arrived,
    completed,
    skipped,
    cancelled,
  ];
}

abstract final class NotificationEventType {
  static const approach = 'APPROACH';
  static const arrival = 'ARRIVAL';
  static const system = 'SYSTEM';
  static const all = [approach, arrival, system];
}

abstract final class OfflineRegionStatus {
  static const queued = 'QUEUED';
  static const downloading = 'DOWNLOADING';
  static const complete = 'COMPLETE';
  static const failed = 'FAILED';
  static const all = [queued, downloading, complete, failed];
}

@DataClassName('JourneyRow')
class Journeys extends Table {
  TextColumn get id => text()();
  TextColumn get routeId => text()();
  TextColumn get routeVersion => text()();
  TextColumn get stopsVersion => text()();
  TextColumn get status => text().customConstraint(
    "NOT NULL CHECK (status IN ('ACTIVE', 'PAUSED', 'COMPLETED', 'CANCELLED'))",
  )();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get pausedAt => dateTime().nullable()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  RealColumn get lastChainageM => real().withDefault(const Constant(0))();
  RealColumn get distanceTravelledM => real().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('JourneyStopRow')
class JourneyStops extends Table {
  TextColumn get journeyId =>
      text().references(Journeys, #id, onDelete: KeyAction.cascade)();
  TextColumn get stopId => text()();
  IntColumn get sequence => integer()();
  RealColumn get stopChainageM => real()();
  TextColumn get state => text().customConstraint(
    "NOT NULL CHECK (state IN ('PENDING', 'NOTIFIED', 'ARRIVED', 'COMPLETED', 'SKIPPED', 'CANCELLED'))",
  )();
  DateTimeColumn get notifiedAt => dateTime().nullable()();
  DateTimeColumn get arrivedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get skippedReason => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {journeyId, stopId};
}

@DataClassName('NotificationEventRow')
class NotificationEvents extends Table {
  TextColumn get id => text()();
  TextColumn get journeyId =>
      text().references(Journeys, #id, onDelete: KeyAction.cascade)();
  TextColumn get routeId => text()();

  /// Null for system notifications not tied to a stop.
  TextColumn get stopId => text().nullable()();
  TextColumn get type => text().customConstraint(
    "NOT NULL CHECK (type IN ('APPROACH', 'ARRIVAL', 'SYSTEM'))",
  )();
  TextColumn get title => text()();
  TextColumn get body => text()();
  RealColumn get distanceAlongRouteM => real().nullable()();
  RealColumn get fixAccuracyM => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get tappedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  /// The duplicate-notification guard: one APPROACH and one ARRIVAL per stop
  /// per journey. (SQLite treats NULL stop ids as distinct, so SYSTEM events
  /// are unaffected.)
  @override
  List<Set<Column>> get uniqueKeys => [
    {journeyId, stopId, type},
  ];
}

@DataClassName('StopEventRow')
class StopEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get journeyId =>
      text().references(Journeys, #id, onDelete: KeyAction.cascade)();
  TextColumn get stopId => text()();
  TextColumn get fromState => text()();
  TextColumn get toState => text()();

  /// AUTO (detected by the app) or DRIVER (manual action).
  TextColumn get trigger => text().customConstraint(
    "NOT NULL CHECK (\"trigger\" IN ('AUTO', 'DRIVER'))",
  )();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('PositionLogRow')
class PositionLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get journeyId =>
      text().references(Journeys, #id, onDelete: KeyAction.cascade)();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get accuracyM => real()();
  RealColumn get speedMps => real().nullable()();
  RealColumn get bearingDeg => real().nullable()();
  RealColumn get chainageM => real().nullable()();
  RealColumn get crossTrackM => real().nullable()();
  DateTimeColumn get recordedAt => dateTime()();
  BoolColumn get accepted => boolean()();
}

@DataClassName('OfflineRegionRow')
class OfflineRegions extends Table {
  TextColumn get id => text()();
  TextColumn get routeId => text()();
  TextColumn get packageVersion => text()();
  IntColumn get maplibreRegionId => integer().nullable()();
  TextColumn get status => text().customConstraint(
    "NOT NULL CHECK (status IN ('QUEUED', 'DOWNLOADING', 'COMPLETE', 'FAILED'))",
  )();
  IntColumn get completedResources =>
      integer().withDefault(const Constant(0))();
  IntColumn get requiredResources => integer().withDefault(const Constant(0))();
  IntColumn get bytes => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Routes the driver created on the phone. [draftJson] holds the picked
/// points and stops (see CustomRouteDraft); [geometryGeoJson] the road line
/// calculated when the route was saved, so journeys never need internet.
@DataClassName('CustomRouteRow')
class CustomRoutes extends Table {
  TextColumn get routeId => text()();
  TextColumn get name => text()();
  TextColumn get draftJson => text()();
  TextColumn get geometryGeoJson => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {routeId};
}

/// Small app preferences, such as the selected route.
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
