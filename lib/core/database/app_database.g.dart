// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $JourneysTable extends Journeys
    with TableInfo<$JourneysTable, JourneyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JourneysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeVersionMeta = const VerificationMeta(
    'routeVersion',
  );
  @override
  late final GeneratedColumn<String> routeVersion = GeneratedColumn<String>(
    'route_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stopsVersionMeta = const VerificationMeta(
    'stopsVersion',
  );
  @override
  late final GeneratedColumn<String> stopsVersion = GeneratedColumn<String>(
    'stops_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (status IN (\'ACTIVE\', \'PAUSED\', \'COMPLETED\', \'CANCELLED\'))',
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastChainageMMeta = const VerificationMeta(
    'lastChainageM',
  );
  @override
  late final GeneratedColumn<double> lastChainageM = GeneratedColumn<double>(
    'last_chainage_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _distanceTravelledMMeta =
      const VerificationMeta('distanceTravelledM');
  @override
  late final GeneratedColumn<double> distanceTravelledM =
      GeneratedColumn<double>(
        'distance_travelled_m',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routeId,
    routeVersion,
    stopsVersion,
    status,
    startedAt,
    pausedAt,
    endedAt,
    lastChainageM,
    distanceTravelledM,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journeys';
  @override
  VerificationContext validateIntegrity(
    Insertable<JourneyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('route_version')) {
      context.handle(
        _routeVersionMeta,
        routeVersion.isAcceptableOrUnknown(
          data['route_version']!,
          _routeVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_routeVersionMeta);
    }
    if (data.containsKey('stops_version')) {
      context.handle(
        _stopsVersionMeta,
        stopsVersion.isAcceptableOrUnknown(
          data['stops_version']!,
          _stopsVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stopsVersionMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('last_chainage_m')) {
      context.handle(
        _lastChainageMMeta,
        lastChainageM.isAcceptableOrUnknown(
          data['last_chainage_m']!,
          _lastChainageMMeta,
        ),
      );
    }
    if (data.containsKey('distance_travelled_m')) {
      context.handle(
        _distanceTravelledMMeta,
        distanceTravelledM.isAcceptableOrUnknown(
          data['distance_travelled_m']!,
          _distanceTravelledMMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JourneyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JourneyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      routeVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_version'],
      )!,
      stopsVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stops_version'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      lastChainageM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_chainage_m'],
      )!,
      distanceTravelledM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_travelled_m'],
      )!,
    );
  }

  @override
  $JourneysTable createAlias(String alias) {
    return $JourneysTable(attachedDatabase, alias);
  }
}

class JourneyRow extends DataClass implements Insertable<JourneyRow> {
  final String id;
  final String routeId;
  final String routeVersion;
  final String stopsVersion;
  final String status;
  final DateTime startedAt;
  final DateTime? pausedAt;
  final DateTime? endedAt;
  final double lastChainageM;
  final double distanceTravelledM;
  const JourneyRow({
    required this.id,
    required this.routeId,
    required this.routeVersion,
    required this.stopsVersion,
    required this.status,
    required this.startedAt,
    this.pausedAt,
    this.endedAt,
    required this.lastChainageM,
    required this.distanceTravelledM,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['route_id'] = Variable<String>(routeId);
    map['route_version'] = Variable<String>(routeVersion);
    map['stops_version'] = Variable<String>(stopsVersion);
    map['status'] = Variable<String>(status);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['last_chainage_m'] = Variable<double>(lastChainageM);
    map['distance_travelled_m'] = Variable<double>(distanceTravelledM);
    return map;
  }

  JourneysCompanion toCompanion(bool nullToAbsent) {
    return JourneysCompanion(
      id: Value(id),
      routeId: Value(routeId),
      routeVersion: Value(routeVersion),
      stopsVersion: Value(stopsVersion),
      status: Value(status),
      startedAt: Value(startedAt),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      lastChainageM: Value(lastChainageM),
      distanceTravelledM: Value(distanceTravelledM),
    );
  }

  factory JourneyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JourneyRow(
      id: serializer.fromJson<String>(json['id']),
      routeId: serializer.fromJson<String>(json['routeId']),
      routeVersion: serializer.fromJson<String>(json['routeVersion']),
      stopsVersion: serializer.fromJson<String>(json['stopsVersion']),
      status: serializer.fromJson<String>(json['status']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      lastChainageM: serializer.fromJson<double>(json['lastChainageM']),
      distanceTravelledM: serializer.fromJson<double>(
        json['distanceTravelledM'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routeId': serializer.toJson<String>(routeId),
      'routeVersion': serializer.toJson<String>(routeVersion),
      'stopsVersion': serializer.toJson<String>(stopsVersion),
      'status': serializer.toJson<String>(status),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'lastChainageM': serializer.toJson<double>(lastChainageM),
      'distanceTravelledM': serializer.toJson<double>(distanceTravelledM),
    };
  }

  JourneyRow copyWith({
    String? id,
    String? routeId,
    String? routeVersion,
    String? stopsVersion,
    String? status,
    DateTime? startedAt,
    Value<DateTime?> pausedAt = const Value.absent(),
    Value<DateTime?> endedAt = const Value.absent(),
    double? lastChainageM,
    double? distanceTravelledM,
  }) => JourneyRow(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    routeVersion: routeVersion ?? this.routeVersion,
    stopsVersion: stopsVersion ?? this.stopsVersion,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    lastChainageM: lastChainageM ?? this.lastChainageM,
    distanceTravelledM: distanceTravelledM ?? this.distanceTravelledM,
  );
  JourneyRow copyWithCompanion(JourneysCompanion data) {
    return JourneyRow(
      id: data.id.present ? data.id.value : this.id,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      routeVersion: data.routeVersion.present
          ? data.routeVersion.value
          : this.routeVersion,
      stopsVersion: data.stopsVersion.present
          ? data.stopsVersion.value
          : this.stopsVersion,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      lastChainageM: data.lastChainageM.present
          ? data.lastChainageM.value
          : this.lastChainageM,
      distanceTravelledM: data.distanceTravelledM.present
          ? data.distanceTravelledM.value
          : this.distanceTravelledM,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JourneyRow(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('routeVersion: $routeVersion, ')
          ..write('stopsVersion: $stopsVersion, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('lastChainageM: $lastChainageM, ')
          ..write('distanceTravelledM: $distanceTravelledM')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routeId,
    routeVersion,
    stopsVersion,
    status,
    startedAt,
    pausedAt,
    endedAt,
    lastChainageM,
    distanceTravelledM,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JourneyRow &&
          other.id == this.id &&
          other.routeId == this.routeId &&
          other.routeVersion == this.routeVersion &&
          other.stopsVersion == this.stopsVersion &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.pausedAt == this.pausedAt &&
          other.endedAt == this.endedAt &&
          other.lastChainageM == this.lastChainageM &&
          other.distanceTravelledM == this.distanceTravelledM);
}

class JourneysCompanion extends UpdateCompanion<JourneyRow> {
  final Value<String> id;
  final Value<String> routeId;
  final Value<String> routeVersion;
  final Value<String> stopsVersion;
  final Value<String> status;
  final Value<DateTime> startedAt;
  final Value<DateTime?> pausedAt;
  final Value<DateTime?> endedAt;
  final Value<double> lastChainageM;
  final Value<double> distanceTravelledM;
  final Value<int> rowid;
  const JourneysCompanion({
    this.id = const Value.absent(),
    this.routeId = const Value.absent(),
    this.routeVersion = const Value.absent(),
    this.stopsVersion = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.lastChainageM = const Value.absent(),
    this.distanceTravelledM = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JourneysCompanion.insert({
    required String id,
    required String routeId,
    required String routeVersion,
    required String stopsVersion,
    required String status,
    required DateTime startedAt,
    this.pausedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.lastChainageM = const Value.absent(),
    this.distanceTravelledM = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routeId = Value(routeId),
       routeVersion = Value(routeVersion),
       stopsVersion = Value(stopsVersion),
       status = Value(status),
       startedAt = Value(startedAt);
  static Insertable<JourneyRow> custom({
    Expression<String>? id,
    Expression<String>? routeId,
    Expression<String>? routeVersion,
    Expression<String>? stopsVersion,
    Expression<String>? status,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? pausedAt,
    Expression<DateTime>? endedAt,
    Expression<double>? lastChainageM,
    Expression<double>? distanceTravelledM,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routeId != null) 'route_id': routeId,
      if (routeVersion != null) 'route_version': routeVersion,
      if (stopsVersion != null) 'stops_version': stopsVersion,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (lastChainageM != null) 'last_chainage_m': lastChainageM,
      if (distanceTravelledM != null)
        'distance_travelled_m': distanceTravelledM,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JourneysCompanion copyWith({
    Value<String>? id,
    Value<String>? routeId,
    Value<String>? routeVersion,
    Value<String>? stopsVersion,
    Value<String>? status,
    Value<DateTime>? startedAt,
    Value<DateTime?>? pausedAt,
    Value<DateTime?>? endedAt,
    Value<double>? lastChainageM,
    Value<double>? distanceTravelledM,
    Value<int>? rowid,
  }) {
    return JourneysCompanion(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      routeVersion: routeVersion ?? this.routeVersion,
      stopsVersion: stopsVersion ?? this.stopsVersion,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      pausedAt: pausedAt ?? this.pausedAt,
      endedAt: endedAt ?? this.endedAt,
      lastChainageM: lastChainageM ?? this.lastChainageM,
      distanceTravelledM: distanceTravelledM ?? this.distanceTravelledM,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (routeVersion.present) {
      map['route_version'] = Variable<String>(routeVersion.value);
    }
    if (stopsVersion.present) {
      map['stops_version'] = Variable<String>(stopsVersion.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (lastChainageM.present) {
      map['last_chainage_m'] = Variable<double>(lastChainageM.value);
    }
    if (distanceTravelledM.present) {
      map['distance_travelled_m'] = Variable<double>(distanceTravelledM.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JourneysCompanion(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('routeVersion: $routeVersion, ')
          ..write('stopsVersion: $stopsVersion, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('lastChainageM: $lastChainageM, ')
          ..write('distanceTravelledM: $distanceTravelledM, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JourneyStopsTable extends JourneyStops
    with TableInfo<$JourneyStopsTable, JourneyStopRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JourneyStopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _journeyIdMeta = const VerificationMeta(
    'journeyId',
  );
  @override
  late final GeneratedColumn<String> journeyId = GeneratedColumn<String>(
    'journey_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES journeys (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stopIdMeta = const VerificationMeta('stopId');
  @override
  late final GeneratedColumn<String> stopId = GeneratedColumn<String>(
    'stop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stopChainageMMeta = const VerificationMeta(
    'stopChainageM',
  );
  @override
  late final GeneratedColumn<double> stopChainageM = GeneratedColumn<double>(
    'stop_chainage_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (state IN (\'PENDING\', \'NOTIFIED\', \'ARRIVED\', \'COMPLETED\', \'SKIPPED\', \'CANCELLED\'))',
  );
  static const VerificationMeta _notifiedAtMeta = const VerificationMeta(
    'notifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> notifiedAt = GeneratedColumn<DateTime>(
    'notified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _arrivedAtMeta = const VerificationMeta(
    'arrivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> arrivedAt = GeneratedColumn<DateTime>(
    'arrived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skippedReasonMeta = const VerificationMeta(
    'skippedReason',
  );
  @override
  late final GeneratedColumn<String> skippedReason = GeneratedColumn<String>(
    'skipped_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    journeyId,
    stopId,
    sequence,
    stopChainageM,
    state,
    notifiedAt,
    arrivedAt,
    completedAt,
    skippedReason,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journey_stops';
  @override
  VerificationContext validateIntegrity(
    Insertable<JourneyStopRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('journey_id')) {
      context.handle(
        _journeyIdMeta,
        journeyId.isAcceptableOrUnknown(data['journey_id']!, _journeyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_journeyIdMeta);
    }
    if (data.containsKey('stop_id')) {
      context.handle(
        _stopIdMeta,
        stopId.isAcceptableOrUnknown(data['stop_id']!, _stopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stopIdMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('stop_chainage_m')) {
      context.handle(
        _stopChainageMMeta,
        stopChainageM.isAcceptableOrUnknown(
          data['stop_chainage_m']!,
          _stopChainageMMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stopChainageMMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('notified_at')) {
      context.handle(
        _notifiedAtMeta,
        notifiedAt.isAcceptableOrUnknown(data['notified_at']!, _notifiedAtMeta),
      );
    }
    if (data.containsKey('arrived_at')) {
      context.handle(
        _arrivedAtMeta,
        arrivedAt.isAcceptableOrUnknown(data['arrived_at']!, _arrivedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('skipped_reason')) {
      context.handle(
        _skippedReasonMeta,
        skippedReason.isAcceptableOrUnknown(
          data['skipped_reason']!,
          _skippedReasonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {journeyId, stopId};
  @override
  JourneyStopRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JourneyStopRow(
      journeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journey_id'],
      )!,
      stopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_id'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      stopChainageM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stop_chainage_m'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      notifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}notified_at'],
      ),
      arrivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}arrived_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      skippedReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skipped_reason'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $JourneyStopsTable createAlias(String alias) {
    return $JourneyStopsTable(attachedDatabase, alias);
  }
}

class JourneyStopRow extends DataClass implements Insertable<JourneyStopRow> {
  final String journeyId;
  final String stopId;
  final int sequence;
  final double stopChainageM;
  final String state;
  final DateTime? notifiedAt;
  final DateTime? arrivedAt;
  final DateTime? completedAt;
  final String? skippedReason;
  final DateTime updatedAt;
  const JourneyStopRow({
    required this.journeyId,
    required this.stopId,
    required this.sequence,
    required this.stopChainageM,
    required this.state,
    this.notifiedAt,
    this.arrivedAt,
    this.completedAt,
    this.skippedReason,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['journey_id'] = Variable<String>(journeyId);
    map['stop_id'] = Variable<String>(stopId);
    map['sequence'] = Variable<int>(sequence);
    map['stop_chainage_m'] = Variable<double>(stopChainageM);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || notifiedAt != null) {
      map['notified_at'] = Variable<DateTime>(notifiedAt);
    }
    if (!nullToAbsent || arrivedAt != null) {
      map['arrived_at'] = Variable<DateTime>(arrivedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || skippedReason != null) {
      map['skipped_reason'] = Variable<String>(skippedReason);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  JourneyStopsCompanion toCompanion(bool nullToAbsent) {
    return JourneyStopsCompanion(
      journeyId: Value(journeyId),
      stopId: Value(stopId),
      sequence: Value(sequence),
      stopChainageM: Value(stopChainageM),
      state: Value(state),
      notifiedAt: notifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(notifiedAt),
      arrivedAt: arrivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(arrivedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      skippedReason: skippedReason == null && nullToAbsent
          ? const Value.absent()
          : Value(skippedReason),
      updatedAt: Value(updatedAt),
    );
  }

  factory JourneyStopRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JourneyStopRow(
      journeyId: serializer.fromJson<String>(json['journeyId']),
      stopId: serializer.fromJson<String>(json['stopId']),
      sequence: serializer.fromJson<int>(json['sequence']),
      stopChainageM: serializer.fromJson<double>(json['stopChainageM']),
      state: serializer.fromJson<String>(json['state']),
      notifiedAt: serializer.fromJson<DateTime?>(json['notifiedAt']),
      arrivedAt: serializer.fromJson<DateTime?>(json['arrivedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      skippedReason: serializer.fromJson<String?>(json['skippedReason']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'journeyId': serializer.toJson<String>(journeyId),
      'stopId': serializer.toJson<String>(stopId),
      'sequence': serializer.toJson<int>(sequence),
      'stopChainageM': serializer.toJson<double>(stopChainageM),
      'state': serializer.toJson<String>(state),
      'notifiedAt': serializer.toJson<DateTime?>(notifiedAt),
      'arrivedAt': serializer.toJson<DateTime?>(arrivedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'skippedReason': serializer.toJson<String?>(skippedReason),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  JourneyStopRow copyWith({
    String? journeyId,
    String? stopId,
    int? sequence,
    double? stopChainageM,
    String? state,
    Value<DateTime?> notifiedAt = const Value.absent(),
    Value<DateTime?> arrivedAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> skippedReason = const Value.absent(),
    DateTime? updatedAt,
  }) => JourneyStopRow(
    journeyId: journeyId ?? this.journeyId,
    stopId: stopId ?? this.stopId,
    sequence: sequence ?? this.sequence,
    stopChainageM: stopChainageM ?? this.stopChainageM,
    state: state ?? this.state,
    notifiedAt: notifiedAt.present ? notifiedAt.value : this.notifiedAt,
    arrivedAt: arrivedAt.present ? arrivedAt.value : this.arrivedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    skippedReason: skippedReason.present
        ? skippedReason.value
        : this.skippedReason,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  JourneyStopRow copyWithCompanion(JourneyStopsCompanion data) {
    return JourneyStopRow(
      journeyId: data.journeyId.present ? data.journeyId.value : this.journeyId,
      stopId: data.stopId.present ? data.stopId.value : this.stopId,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      stopChainageM: data.stopChainageM.present
          ? data.stopChainageM.value
          : this.stopChainageM,
      state: data.state.present ? data.state.value : this.state,
      notifiedAt: data.notifiedAt.present
          ? data.notifiedAt.value
          : this.notifiedAt,
      arrivedAt: data.arrivedAt.present ? data.arrivedAt.value : this.arrivedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      skippedReason: data.skippedReason.present
          ? data.skippedReason.value
          : this.skippedReason,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JourneyStopRow(')
          ..write('journeyId: $journeyId, ')
          ..write('stopId: $stopId, ')
          ..write('sequence: $sequence, ')
          ..write('stopChainageM: $stopChainageM, ')
          ..write('state: $state, ')
          ..write('notifiedAt: $notifiedAt, ')
          ..write('arrivedAt: $arrivedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('skippedReason: $skippedReason, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    journeyId,
    stopId,
    sequence,
    stopChainageM,
    state,
    notifiedAt,
    arrivedAt,
    completedAt,
    skippedReason,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JourneyStopRow &&
          other.journeyId == this.journeyId &&
          other.stopId == this.stopId &&
          other.sequence == this.sequence &&
          other.stopChainageM == this.stopChainageM &&
          other.state == this.state &&
          other.notifiedAt == this.notifiedAt &&
          other.arrivedAt == this.arrivedAt &&
          other.completedAt == this.completedAt &&
          other.skippedReason == this.skippedReason &&
          other.updatedAt == this.updatedAt);
}

class JourneyStopsCompanion extends UpdateCompanion<JourneyStopRow> {
  final Value<String> journeyId;
  final Value<String> stopId;
  final Value<int> sequence;
  final Value<double> stopChainageM;
  final Value<String> state;
  final Value<DateTime?> notifiedAt;
  final Value<DateTime?> arrivedAt;
  final Value<DateTime?> completedAt;
  final Value<String?> skippedReason;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const JourneyStopsCompanion({
    this.journeyId = const Value.absent(),
    this.stopId = const Value.absent(),
    this.sequence = const Value.absent(),
    this.stopChainageM = const Value.absent(),
    this.state = const Value.absent(),
    this.notifiedAt = const Value.absent(),
    this.arrivedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.skippedReason = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JourneyStopsCompanion.insert({
    required String journeyId,
    required String stopId,
    required int sequence,
    required double stopChainageM,
    required String state,
    this.notifiedAt = const Value.absent(),
    this.arrivedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.skippedReason = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : journeyId = Value(journeyId),
       stopId = Value(stopId),
       sequence = Value(sequence),
       stopChainageM = Value(stopChainageM),
       state = Value(state),
       updatedAt = Value(updatedAt);
  static Insertable<JourneyStopRow> custom({
    Expression<String>? journeyId,
    Expression<String>? stopId,
    Expression<int>? sequence,
    Expression<double>? stopChainageM,
    Expression<String>? state,
    Expression<DateTime>? notifiedAt,
    Expression<DateTime>? arrivedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? skippedReason,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (journeyId != null) 'journey_id': journeyId,
      if (stopId != null) 'stop_id': stopId,
      if (sequence != null) 'sequence': sequence,
      if (stopChainageM != null) 'stop_chainage_m': stopChainageM,
      if (state != null) 'state': state,
      if (notifiedAt != null) 'notified_at': notifiedAt,
      if (arrivedAt != null) 'arrived_at': arrivedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (skippedReason != null) 'skipped_reason': skippedReason,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JourneyStopsCompanion copyWith({
    Value<String>? journeyId,
    Value<String>? stopId,
    Value<int>? sequence,
    Value<double>? stopChainageM,
    Value<String>? state,
    Value<DateTime?>? notifiedAt,
    Value<DateTime?>? arrivedAt,
    Value<DateTime?>? completedAt,
    Value<String?>? skippedReason,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return JourneyStopsCompanion(
      journeyId: journeyId ?? this.journeyId,
      stopId: stopId ?? this.stopId,
      sequence: sequence ?? this.sequence,
      stopChainageM: stopChainageM ?? this.stopChainageM,
      state: state ?? this.state,
      notifiedAt: notifiedAt ?? this.notifiedAt,
      arrivedAt: arrivedAt ?? this.arrivedAt,
      completedAt: completedAt ?? this.completedAt,
      skippedReason: skippedReason ?? this.skippedReason,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (journeyId.present) {
      map['journey_id'] = Variable<String>(journeyId.value);
    }
    if (stopId.present) {
      map['stop_id'] = Variable<String>(stopId.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (stopChainageM.present) {
      map['stop_chainage_m'] = Variable<double>(stopChainageM.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (notifiedAt.present) {
      map['notified_at'] = Variable<DateTime>(notifiedAt.value);
    }
    if (arrivedAt.present) {
      map['arrived_at'] = Variable<DateTime>(arrivedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (skippedReason.present) {
      map['skipped_reason'] = Variable<String>(skippedReason.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JourneyStopsCompanion(')
          ..write('journeyId: $journeyId, ')
          ..write('stopId: $stopId, ')
          ..write('sequence: $sequence, ')
          ..write('stopChainageM: $stopChainageM, ')
          ..write('state: $state, ')
          ..write('notifiedAt: $notifiedAt, ')
          ..write('arrivedAt: $arrivedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('skippedReason: $skippedReason, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationEventsTable extends NotificationEvents
    with TableInfo<$NotificationEventsTable, NotificationEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _journeyIdMeta = const VerificationMeta(
    'journeyId',
  );
  @override
  late final GeneratedColumn<String> journeyId = GeneratedColumn<String>(
    'journey_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES journeys (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stopIdMeta = const VerificationMeta('stopId');
  @override
  late final GeneratedColumn<String> stopId = GeneratedColumn<String>(
    'stop_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (type IN (\'APPROACH\', \'ARRIVAL\', \'SYSTEM\'))',
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceAlongRouteMMeta =
      const VerificationMeta('distanceAlongRouteM');
  @override
  late final GeneratedColumn<double> distanceAlongRouteM =
      GeneratedColumn<double>(
        'distance_along_route_m',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _fixAccuracyMMeta = const VerificationMeta(
    'fixAccuracyM',
  );
  @override
  late final GeneratedColumn<double> fixAccuracyM = GeneratedColumn<double>(
    'fix_accuracy_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tappedAtMeta = const VerificationMeta(
    'tappedAt',
  );
  @override
  late final GeneratedColumn<DateTime> tappedAt = GeneratedColumn<DateTime>(
    'tapped_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    journeyId,
    routeId,
    stopId,
    type,
    title,
    body,
    distanceAlongRouteM,
    fixAccuracyM,
    createdAt,
    tappedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('journey_id')) {
      context.handle(
        _journeyIdMeta,
        journeyId.isAcceptableOrUnknown(data['journey_id']!, _journeyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_journeyIdMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('stop_id')) {
      context.handle(
        _stopIdMeta,
        stopId.isAcceptableOrUnknown(data['stop_id']!, _stopIdMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('distance_along_route_m')) {
      context.handle(
        _distanceAlongRouteMMeta,
        distanceAlongRouteM.isAcceptableOrUnknown(
          data['distance_along_route_m']!,
          _distanceAlongRouteMMeta,
        ),
      );
    }
    if (data.containsKey('fix_accuracy_m')) {
      context.handle(
        _fixAccuracyMMeta,
        fixAccuracyM.isAcceptableOrUnknown(
          data['fix_accuracy_m']!,
          _fixAccuracyMMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('tapped_at')) {
      context.handle(
        _tappedAtMeta,
        tappedAt.isAcceptableOrUnknown(data['tapped_at']!, _tappedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {journeyId, stopId, type},
  ];
  @override
  NotificationEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      journeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journey_id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      stopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      distanceAlongRouteM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_along_route_m'],
      ),
      fixAccuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fix_accuracy_m'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      tappedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tapped_at'],
      ),
    );
  }

  @override
  $NotificationEventsTable createAlias(String alias) {
    return $NotificationEventsTable(attachedDatabase, alias);
  }
}

class NotificationEventRow extends DataClass
    implements Insertable<NotificationEventRow> {
  final String id;
  final String journeyId;
  final String routeId;

  /// Null for system notifications not tied to a stop.
  final String? stopId;
  final String type;
  final String title;
  final String body;
  final double? distanceAlongRouteM;
  final double? fixAccuracyM;
  final DateTime createdAt;
  final DateTime? tappedAt;
  const NotificationEventRow({
    required this.id,
    required this.journeyId,
    required this.routeId,
    this.stopId,
    required this.type,
    required this.title,
    required this.body,
    this.distanceAlongRouteM,
    this.fixAccuracyM,
    required this.createdAt,
    this.tappedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['journey_id'] = Variable<String>(journeyId);
    map['route_id'] = Variable<String>(routeId);
    if (!nullToAbsent || stopId != null) {
      map['stop_id'] = Variable<String>(stopId);
    }
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || distanceAlongRouteM != null) {
      map['distance_along_route_m'] = Variable<double>(distanceAlongRouteM);
    }
    if (!nullToAbsent || fixAccuracyM != null) {
      map['fix_accuracy_m'] = Variable<double>(fixAccuracyM);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || tappedAt != null) {
      map['tapped_at'] = Variable<DateTime>(tappedAt);
    }
    return map;
  }

  NotificationEventsCompanion toCompanion(bool nullToAbsent) {
    return NotificationEventsCompanion(
      id: Value(id),
      journeyId: Value(journeyId),
      routeId: Value(routeId),
      stopId: stopId == null && nullToAbsent
          ? const Value.absent()
          : Value(stopId),
      type: Value(type),
      title: Value(title),
      body: Value(body),
      distanceAlongRouteM: distanceAlongRouteM == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceAlongRouteM),
      fixAccuracyM: fixAccuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(fixAccuracyM),
      createdAt: Value(createdAt),
      tappedAt: tappedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(tappedAt),
    );
  }

  factory NotificationEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationEventRow(
      id: serializer.fromJson<String>(json['id']),
      journeyId: serializer.fromJson<String>(json['journeyId']),
      routeId: serializer.fromJson<String>(json['routeId']),
      stopId: serializer.fromJson<String?>(json['stopId']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      distanceAlongRouteM: serializer.fromJson<double?>(
        json['distanceAlongRouteM'],
      ),
      fixAccuracyM: serializer.fromJson<double?>(json['fixAccuracyM']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      tappedAt: serializer.fromJson<DateTime?>(json['tappedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'journeyId': serializer.toJson<String>(journeyId),
      'routeId': serializer.toJson<String>(routeId),
      'stopId': serializer.toJson<String?>(stopId),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'distanceAlongRouteM': serializer.toJson<double?>(distanceAlongRouteM),
      'fixAccuracyM': serializer.toJson<double?>(fixAccuracyM),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'tappedAt': serializer.toJson<DateTime?>(tappedAt),
    };
  }

  NotificationEventRow copyWith({
    String? id,
    String? journeyId,
    String? routeId,
    Value<String?> stopId = const Value.absent(),
    String? type,
    String? title,
    String? body,
    Value<double?> distanceAlongRouteM = const Value.absent(),
    Value<double?> fixAccuracyM = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> tappedAt = const Value.absent(),
  }) => NotificationEventRow(
    id: id ?? this.id,
    journeyId: journeyId ?? this.journeyId,
    routeId: routeId ?? this.routeId,
    stopId: stopId.present ? stopId.value : this.stopId,
    type: type ?? this.type,
    title: title ?? this.title,
    body: body ?? this.body,
    distanceAlongRouteM: distanceAlongRouteM.present
        ? distanceAlongRouteM.value
        : this.distanceAlongRouteM,
    fixAccuracyM: fixAccuracyM.present ? fixAccuracyM.value : this.fixAccuracyM,
    createdAt: createdAt ?? this.createdAt,
    tappedAt: tappedAt.present ? tappedAt.value : this.tappedAt,
  );
  NotificationEventRow copyWithCompanion(NotificationEventsCompanion data) {
    return NotificationEventRow(
      id: data.id.present ? data.id.value : this.id,
      journeyId: data.journeyId.present ? data.journeyId.value : this.journeyId,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      stopId: data.stopId.present ? data.stopId.value : this.stopId,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      distanceAlongRouteM: data.distanceAlongRouteM.present
          ? data.distanceAlongRouteM.value
          : this.distanceAlongRouteM,
      fixAccuracyM: data.fixAccuracyM.present
          ? data.fixAccuracyM.value
          : this.fixAccuracyM,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      tappedAt: data.tappedAt.present ? data.tappedAt.value : this.tappedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationEventRow(')
          ..write('id: $id, ')
          ..write('journeyId: $journeyId, ')
          ..write('routeId: $routeId, ')
          ..write('stopId: $stopId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('distanceAlongRouteM: $distanceAlongRouteM, ')
          ..write('fixAccuracyM: $fixAccuracyM, ')
          ..write('createdAt: $createdAt, ')
          ..write('tappedAt: $tappedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    journeyId,
    routeId,
    stopId,
    type,
    title,
    body,
    distanceAlongRouteM,
    fixAccuracyM,
    createdAt,
    tappedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationEventRow &&
          other.id == this.id &&
          other.journeyId == this.journeyId &&
          other.routeId == this.routeId &&
          other.stopId == this.stopId &&
          other.type == this.type &&
          other.title == this.title &&
          other.body == this.body &&
          other.distanceAlongRouteM == this.distanceAlongRouteM &&
          other.fixAccuracyM == this.fixAccuracyM &&
          other.createdAt == this.createdAt &&
          other.tappedAt == this.tappedAt);
}

class NotificationEventsCompanion
    extends UpdateCompanion<NotificationEventRow> {
  final Value<String> id;
  final Value<String> journeyId;
  final Value<String> routeId;
  final Value<String?> stopId;
  final Value<String> type;
  final Value<String> title;
  final Value<String> body;
  final Value<double?> distanceAlongRouteM;
  final Value<double?> fixAccuracyM;
  final Value<DateTime> createdAt;
  final Value<DateTime?> tappedAt;
  final Value<int> rowid;
  const NotificationEventsCompanion({
    this.id = const Value.absent(),
    this.journeyId = const Value.absent(),
    this.routeId = const Value.absent(),
    this.stopId = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.distanceAlongRouteM = const Value.absent(),
    this.fixAccuracyM = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.tappedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationEventsCompanion.insert({
    required String id,
    required String journeyId,
    required String routeId,
    this.stopId = const Value.absent(),
    required String type,
    required String title,
    required String body,
    this.distanceAlongRouteM = const Value.absent(),
    this.fixAccuracyM = const Value.absent(),
    required DateTime createdAt,
    this.tappedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       journeyId = Value(journeyId),
       routeId = Value(routeId),
       type = Value(type),
       title = Value(title),
       body = Value(body),
       createdAt = Value(createdAt);
  static Insertable<NotificationEventRow> custom({
    Expression<String>? id,
    Expression<String>? journeyId,
    Expression<String>? routeId,
    Expression<String>? stopId,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? body,
    Expression<double>? distanceAlongRouteM,
    Expression<double>? fixAccuracyM,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? tappedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (journeyId != null) 'journey_id': journeyId,
      if (routeId != null) 'route_id': routeId,
      if (stopId != null) 'stop_id': stopId,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (distanceAlongRouteM != null)
        'distance_along_route_m': distanceAlongRouteM,
      if (fixAccuracyM != null) 'fix_accuracy_m': fixAccuracyM,
      if (createdAt != null) 'created_at': createdAt,
      if (tappedAt != null) 'tapped_at': tappedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? journeyId,
    Value<String>? routeId,
    Value<String?>? stopId,
    Value<String>? type,
    Value<String>? title,
    Value<String>? body,
    Value<double?>? distanceAlongRouteM,
    Value<double?>? fixAccuracyM,
    Value<DateTime>? createdAt,
    Value<DateTime?>? tappedAt,
    Value<int>? rowid,
  }) {
    return NotificationEventsCompanion(
      id: id ?? this.id,
      journeyId: journeyId ?? this.journeyId,
      routeId: routeId ?? this.routeId,
      stopId: stopId ?? this.stopId,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      distanceAlongRouteM: distanceAlongRouteM ?? this.distanceAlongRouteM,
      fixAccuracyM: fixAccuracyM ?? this.fixAccuracyM,
      createdAt: createdAt ?? this.createdAt,
      tappedAt: tappedAt ?? this.tappedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (journeyId.present) {
      map['journey_id'] = Variable<String>(journeyId.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (stopId.present) {
      map['stop_id'] = Variable<String>(stopId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (distanceAlongRouteM.present) {
      map['distance_along_route_m'] = Variable<double>(
        distanceAlongRouteM.value,
      );
    }
    if (fixAccuracyM.present) {
      map['fix_accuracy_m'] = Variable<double>(fixAccuracyM.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (tappedAt.present) {
      map['tapped_at'] = Variable<DateTime>(tappedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationEventsCompanion(')
          ..write('id: $id, ')
          ..write('journeyId: $journeyId, ')
          ..write('routeId: $routeId, ')
          ..write('stopId: $stopId, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('distanceAlongRouteM: $distanceAlongRouteM, ')
          ..write('fixAccuracyM: $fixAccuracyM, ')
          ..write('createdAt: $createdAt, ')
          ..write('tappedAt: $tappedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StopEventsTable extends StopEvents
    with TableInfo<$StopEventsTable, StopEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StopEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _journeyIdMeta = const VerificationMeta(
    'journeyId',
  );
  @override
  late final GeneratedColumn<String> journeyId = GeneratedColumn<String>(
    'journey_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES journeys (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stopIdMeta = const VerificationMeta('stopId');
  @override
  late final GeneratedColumn<String> stopId = GeneratedColumn<String>(
    'stop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromStateMeta = const VerificationMeta(
    'fromState',
  );
  @override
  late final GeneratedColumn<String> fromState = GeneratedColumn<String>(
    'from_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toStateMeta = const VerificationMeta(
    'toState',
  );
  @override
  late final GeneratedColumn<String> toState = GeneratedColumn<String>(
    'to_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerMeta = const VerificationMeta(
    'trigger',
  );
  @override
  late final GeneratedColumn<String> trigger = GeneratedColumn<String>(
    'trigger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK ("trigger" IN (\'AUTO\', \'DRIVER\'))',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    journeyId,
    stopId,
    fromState,
    toState,
    trigger,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stop_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<StopEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('journey_id')) {
      context.handle(
        _journeyIdMeta,
        journeyId.isAcceptableOrUnknown(data['journey_id']!, _journeyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_journeyIdMeta);
    }
    if (data.containsKey('stop_id')) {
      context.handle(
        _stopIdMeta,
        stopId.isAcceptableOrUnknown(data['stop_id']!, _stopIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stopIdMeta);
    }
    if (data.containsKey('from_state')) {
      context.handle(
        _fromStateMeta,
        fromState.isAcceptableOrUnknown(data['from_state']!, _fromStateMeta),
      );
    } else if (isInserting) {
      context.missing(_fromStateMeta);
    }
    if (data.containsKey('to_state')) {
      context.handle(
        _toStateMeta,
        toState.isAcceptableOrUnknown(data['to_state']!, _toStateMeta),
      );
    } else if (isInserting) {
      context.missing(_toStateMeta);
    }
    if (data.containsKey('trigger')) {
      context.handle(
        _triggerMeta,
        trigger.isAcceptableOrUnknown(data['trigger']!, _triggerMeta),
      );
    } else if (isInserting) {
      context.missing(_triggerMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StopEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StopEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      journeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journey_id'],
      )!,
      stopId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stop_id'],
      )!,
      fromState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_state'],
      )!,
      toState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_state'],
      )!,
      trigger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StopEventsTable createAlias(String alias) {
    return $StopEventsTable(attachedDatabase, alias);
  }
}

class StopEventRow extends DataClass implements Insertable<StopEventRow> {
  final int id;
  final String journeyId;
  final String stopId;
  final String fromState;
  final String toState;

  /// AUTO (detected by the app) or DRIVER (manual action).
  final String trigger;
  final DateTime createdAt;
  const StopEventRow({
    required this.id,
    required this.journeyId,
    required this.stopId,
    required this.fromState,
    required this.toState,
    required this.trigger,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['journey_id'] = Variable<String>(journeyId);
    map['stop_id'] = Variable<String>(stopId);
    map['from_state'] = Variable<String>(fromState);
    map['to_state'] = Variable<String>(toState);
    map['trigger'] = Variable<String>(trigger);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StopEventsCompanion toCompanion(bool nullToAbsent) {
    return StopEventsCompanion(
      id: Value(id),
      journeyId: Value(journeyId),
      stopId: Value(stopId),
      fromState: Value(fromState),
      toState: Value(toState),
      trigger: Value(trigger),
      createdAt: Value(createdAt),
    );
  }

  factory StopEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StopEventRow(
      id: serializer.fromJson<int>(json['id']),
      journeyId: serializer.fromJson<String>(json['journeyId']),
      stopId: serializer.fromJson<String>(json['stopId']),
      fromState: serializer.fromJson<String>(json['fromState']),
      toState: serializer.fromJson<String>(json['toState']),
      trigger: serializer.fromJson<String>(json['trigger']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'journeyId': serializer.toJson<String>(journeyId),
      'stopId': serializer.toJson<String>(stopId),
      'fromState': serializer.toJson<String>(fromState),
      'toState': serializer.toJson<String>(toState),
      'trigger': serializer.toJson<String>(trigger),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StopEventRow copyWith({
    int? id,
    String? journeyId,
    String? stopId,
    String? fromState,
    String? toState,
    String? trigger,
    DateTime? createdAt,
  }) => StopEventRow(
    id: id ?? this.id,
    journeyId: journeyId ?? this.journeyId,
    stopId: stopId ?? this.stopId,
    fromState: fromState ?? this.fromState,
    toState: toState ?? this.toState,
    trigger: trigger ?? this.trigger,
    createdAt: createdAt ?? this.createdAt,
  );
  StopEventRow copyWithCompanion(StopEventsCompanion data) {
    return StopEventRow(
      id: data.id.present ? data.id.value : this.id,
      journeyId: data.journeyId.present ? data.journeyId.value : this.journeyId,
      stopId: data.stopId.present ? data.stopId.value : this.stopId,
      fromState: data.fromState.present ? data.fromState.value : this.fromState,
      toState: data.toState.present ? data.toState.value : this.toState,
      trigger: data.trigger.present ? data.trigger.value : this.trigger,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StopEventRow(')
          ..write('id: $id, ')
          ..write('journeyId: $journeyId, ')
          ..write('stopId: $stopId, ')
          ..write('fromState: $fromState, ')
          ..write('toState: $toState, ')
          ..write('trigger: $trigger, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    journeyId,
    stopId,
    fromState,
    toState,
    trigger,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StopEventRow &&
          other.id == this.id &&
          other.journeyId == this.journeyId &&
          other.stopId == this.stopId &&
          other.fromState == this.fromState &&
          other.toState == this.toState &&
          other.trigger == this.trigger &&
          other.createdAt == this.createdAt);
}

class StopEventsCompanion extends UpdateCompanion<StopEventRow> {
  final Value<int> id;
  final Value<String> journeyId;
  final Value<String> stopId;
  final Value<String> fromState;
  final Value<String> toState;
  final Value<String> trigger;
  final Value<DateTime> createdAt;
  const StopEventsCompanion({
    this.id = const Value.absent(),
    this.journeyId = const Value.absent(),
    this.stopId = const Value.absent(),
    this.fromState = const Value.absent(),
    this.toState = const Value.absent(),
    this.trigger = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StopEventsCompanion.insert({
    this.id = const Value.absent(),
    required String journeyId,
    required String stopId,
    required String fromState,
    required String toState,
    required String trigger,
    required DateTime createdAt,
  }) : journeyId = Value(journeyId),
       stopId = Value(stopId),
       fromState = Value(fromState),
       toState = Value(toState),
       trigger = Value(trigger),
       createdAt = Value(createdAt);
  static Insertable<StopEventRow> custom({
    Expression<int>? id,
    Expression<String>? journeyId,
    Expression<String>? stopId,
    Expression<String>? fromState,
    Expression<String>? toState,
    Expression<String>? trigger,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (journeyId != null) 'journey_id': journeyId,
      if (stopId != null) 'stop_id': stopId,
      if (fromState != null) 'from_state': fromState,
      if (toState != null) 'to_state': toState,
      if (trigger != null) 'trigger': trigger,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StopEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? journeyId,
    Value<String>? stopId,
    Value<String>? fromState,
    Value<String>? toState,
    Value<String>? trigger,
    Value<DateTime>? createdAt,
  }) {
    return StopEventsCompanion(
      id: id ?? this.id,
      journeyId: journeyId ?? this.journeyId,
      stopId: stopId ?? this.stopId,
      fromState: fromState ?? this.fromState,
      toState: toState ?? this.toState,
      trigger: trigger ?? this.trigger,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (journeyId.present) {
      map['journey_id'] = Variable<String>(journeyId.value);
    }
    if (stopId.present) {
      map['stop_id'] = Variable<String>(stopId.value);
    }
    if (fromState.present) {
      map['from_state'] = Variable<String>(fromState.value);
    }
    if (toState.present) {
      map['to_state'] = Variable<String>(toState.value);
    }
    if (trigger.present) {
      map['trigger'] = Variable<String>(trigger.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StopEventsCompanion(')
          ..write('id: $id, ')
          ..write('journeyId: $journeyId, ')
          ..write('stopId: $stopId, ')
          ..write('fromState: $fromState, ')
          ..write('toState: $toState, ')
          ..write('trigger: $trigger, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PositionLogTable extends PositionLog
    with TableInfo<$PositionLogTable, PositionLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PositionLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _journeyIdMeta = const VerificationMeta(
    'journeyId',
  );
  @override
  late final GeneratedColumn<String> journeyId = GeneratedColumn<String>(
    'journey_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES journeys (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accuracyMMeta = const VerificationMeta(
    'accuracyM',
  );
  @override
  late final GeneratedColumn<double> accuracyM = GeneratedColumn<double>(
    'accuracy_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedMpsMeta = const VerificationMeta(
    'speedMps',
  );
  @override
  late final GeneratedColumn<double> speedMps = GeneratedColumn<double>(
    'speed_mps',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bearingDegMeta = const VerificationMeta(
    'bearingDeg',
  );
  @override
  late final GeneratedColumn<double> bearingDeg = GeneratedColumn<double>(
    'bearing_deg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chainageMMeta = const VerificationMeta(
    'chainageM',
  );
  @override
  late final GeneratedColumn<double> chainageM = GeneratedColumn<double>(
    'chainage_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _crossTrackMMeta = const VerificationMeta(
    'crossTrackM',
  );
  @override
  late final GeneratedColumn<double> crossTrackM = GeneratedColumn<double>(
    'cross_track_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedMeta = const VerificationMeta(
    'accepted',
  );
  @override
  late final GeneratedColumn<bool> accepted = GeneratedColumn<bool>(
    'accepted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("accepted" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    journeyId,
    latitude,
    longitude,
    accuracyM,
    speedMps,
    bearingDeg,
    chainageM,
    crossTrackM,
    recordedAt,
    accepted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'position_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<PositionLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('journey_id')) {
      context.handle(
        _journeyIdMeta,
        journeyId.isAcceptableOrUnknown(data['journey_id']!, _journeyIdMeta),
      );
    } else if (isInserting) {
      context.missing(_journeyIdMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('accuracy_m')) {
      context.handle(
        _accuracyMMeta,
        accuracyM.isAcceptableOrUnknown(data['accuracy_m']!, _accuracyMMeta),
      );
    } else if (isInserting) {
      context.missing(_accuracyMMeta);
    }
    if (data.containsKey('speed_mps')) {
      context.handle(
        _speedMpsMeta,
        speedMps.isAcceptableOrUnknown(data['speed_mps']!, _speedMpsMeta),
      );
    }
    if (data.containsKey('bearing_deg')) {
      context.handle(
        _bearingDegMeta,
        bearingDeg.isAcceptableOrUnknown(data['bearing_deg']!, _bearingDegMeta),
      );
    }
    if (data.containsKey('chainage_m')) {
      context.handle(
        _chainageMMeta,
        chainageM.isAcceptableOrUnknown(data['chainage_m']!, _chainageMMeta),
      );
    }
    if (data.containsKey('cross_track_m')) {
      context.handle(
        _crossTrackMMeta,
        crossTrackM.isAcceptableOrUnknown(
          data['cross_track_m']!,
          _crossTrackMMeta,
        ),
      );
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('accepted')) {
      context.handle(
        _acceptedMeta,
        accepted.isAcceptableOrUnknown(data['accepted']!, _acceptedMeta),
      );
    } else if (isInserting) {
      context.missing(_acceptedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PositionLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PositionLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      journeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}journey_id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      accuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_m'],
      )!,
      speedMps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_mps'],
      ),
      bearingDeg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bearing_deg'],
      ),
      chainageM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chainage_m'],
      ),
      crossTrackM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cross_track_m'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recorded_at'],
      )!,
      accepted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}accepted'],
      )!,
    );
  }

  @override
  $PositionLogTable createAlias(String alias) {
    return $PositionLogTable(attachedDatabase, alias);
  }
}

class PositionLogRow extends DataClass implements Insertable<PositionLogRow> {
  final int id;
  final String journeyId;
  final double latitude;
  final double longitude;
  final double accuracyM;
  final double? speedMps;
  final double? bearingDeg;
  final double? chainageM;
  final double? crossTrackM;
  final DateTime recordedAt;
  final bool accepted;
  const PositionLogRow({
    required this.id,
    required this.journeyId,
    required this.latitude,
    required this.longitude,
    required this.accuracyM,
    this.speedMps,
    this.bearingDeg,
    this.chainageM,
    this.crossTrackM,
    required this.recordedAt,
    required this.accepted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['journey_id'] = Variable<String>(journeyId);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['accuracy_m'] = Variable<double>(accuracyM);
    if (!nullToAbsent || speedMps != null) {
      map['speed_mps'] = Variable<double>(speedMps);
    }
    if (!nullToAbsent || bearingDeg != null) {
      map['bearing_deg'] = Variable<double>(bearingDeg);
    }
    if (!nullToAbsent || chainageM != null) {
      map['chainage_m'] = Variable<double>(chainageM);
    }
    if (!nullToAbsent || crossTrackM != null) {
      map['cross_track_m'] = Variable<double>(crossTrackM);
    }
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['accepted'] = Variable<bool>(accepted);
    return map;
  }

  PositionLogCompanion toCompanion(bool nullToAbsent) {
    return PositionLogCompanion(
      id: Value(id),
      journeyId: Value(journeyId),
      latitude: Value(latitude),
      longitude: Value(longitude),
      accuracyM: Value(accuracyM),
      speedMps: speedMps == null && nullToAbsent
          ? const Value.absent()
          : Value(speedMps),
      bearingDeg: bearingDeg == null && nullToAbsent
          ? const Value.absent()
          : Value(bearingDeg),
      chainageM: chainageM == null && nullToAbsent
          ? const Value.absent()
          : Value(chainageM),
      crossTrackM: crossTrackM == null && nullToAbsent
          ? const Value.absent()
          : Value(crossTrackM),
      recordedAt: Value(recordedAt),
      accepted: Value(accepted),
    );
  }

  factory PositionLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PositionLogRow(
      id: serializer.fromJson<int>(json['id']),
      journeyId: serializer.fromJson<String>(json['journeyId']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      accuracyM: serializer.fromJson<double>(json['accuracyM']),
      speedMps: serializer.fromJson<double?>(json['speedMps']),
      bearingDeg: serializer.fromJson<double?>(json['bearingDeg']),
      chainageM: serializer.fromJson<double?>(json['chainageM']),
      crossTrackM: serializer.fromJson<double?>(json['crossTrackM']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      accepted: serializer.fromJson<bool>(json['accepted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'journeyId': serializer.toJson<String>(journeyId),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'accuracyM': serializer.toJson<double>(accuracyM),
      'speedMps': serializer.toJson<double?>(speedMps),
      'bearingDeg': serializer.toJson<double?>(bearingDeg),
      'chainageM': serializer.toJson<double?>(chainageM),
      'crossTrackM': serializer.toJson<double?>(crossTrackM),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'accepted': serializer.toJson<bool>(accepted),
    };
  }

  PositionLogRow copyWith({
    int? id,
    String? journeyId,
    double? latitude,
    double? longitude,
    double? accuracyM,
    Value<double?> speedMps = const Value.absent(),
    Value<double?> bearingDeg = const Value.absent(),
    Value<double?> chainageM = const Value.absent(),
    Value<double?> crossTrackM = const Value.absent(),
    DateTime? recordedAt,
    bool? accepted,
  }) => PositionLogRow(
    id: id ?? this.id,
    journeyId: journeyId ?? this.journeyId,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    accuracyM: accuracyM ?? this.accuracyM,
    speedMps: speedMps.present ? speedMps.value : this.speedMps,
    bearingDeg: bearingDeg.present ? bearingDeg.value : this.bearingDeg,
    chainageM: chainageM.present ? chainageM.value : this.chainageM,
    crossTrackM: crossTrackM.present ? crossTrackM.value : this.crossTrackM,
    recordedAt: recordedAt ?? this.recordedAt,
    accepted: accepted ?? this.accepted,
  );
  PositionLogRow copyWithCompanion(PositionLogCompanion data) {
    return PositionLogRow(
      id: data.id.present ? data.id.value : this.id,
      journeyId: data.journeyId.present ? data.journeyId.value : this.journeyId,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyM: data.accuracyM.present ? data.accuracyM.value : this.accuracyM,
      speedMps: data.speedMps.present ? data.speedMps.value : this.speedMps,
      bearingDeg: data.bearingDeg.present
          ? data.bearingDeg.value
          : this.bearingDeg,
      chainageM: data.chainageM.present ? data.chainageM.value : this.chainageM,
      crossTrackM: data.crossTrackM.present
          ? data.crossTrackM.value
          : this.crossTrackM,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      accepted: data.accepted.present ? data.accepted.value : this.accepted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PositionLogRow(')
          ..write('id: $id, ')
          ..write('journeyId: $journeyId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('speedMps: $speedMps, ')
          ..write('bearingDeg: $bearingDeg, ')
          ..write('chainageM: $chainageM, ')
          ..write('crossTrackM: $crossTrackM, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('accepted: $accepted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    journeyId,
    latitude,
    longitude,
    accuracyM,
    speedMps,
    bearingDeg,
    chainageM,
    crossTrackM,
    recordedAt,
    accepted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PositionLogRow &&
          other.id == this.id &&
          other.journeyId == this.journeyId &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyM == this.accuracyM &&
          other.speedMps == this.speedMps &&
          other.bearingDeg == this.bearingDeg &&
          other.chainageM == this.chainageM &&
          other.crossTrackM == this.crossTrackM &&
          other.recordedAt == this.recordedAt &&
          other.accepted == this.accepted);
}

class PositionLogCompanion extends UpdateCompanion<PositionLogRow> {
  final Value<int> id;
  final Value<String> journeyId;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double> accuracyM;
  final Value<double?> speedMps;
  final Value<double?> bearingDeg;
  final Value<double?> chainageM;
  final Value<double?> crossTrackM;
  final Value<DateTime> recordedAt;
  final Value<bool> accepted;
  const PositionLogCompanion({
    this.id = const Value.absent(),
    this.journeyId = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyM = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.bearingDeg = const Value.absent(),
    this.chainageM = const Value.absent(),
    this.crossTrackM = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.accepted = const Value.absent(),
  });
  PositionLogCompanion.insert({
    this.id = const Value.absent(),
    required String journeyId,
    required double latitude,
    required double longitude,
    required double accuracyM,
    this.speedMps = const Value.absent(),
    this.bearingDeg = const Value.absent(),
    this.chainageM = const Value.absent(),
    this.crossTrackM = const Value.absent(),
    required DateTime recordedAt,
    required bool accepted,
  }) : journeyId = Value(journeyId),
       latitude = Value(latitude),
       longitude = Value(longitude),
       accuracyM = Value(accuracyM),
       recordedAt = Value(recordedAt),
       accepted = Value(accepted);
  static Insertable<PositionLogRow> custom({
    Expression<int>? id,
    Expression<String>? journeyId,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyM,
    Expression<double>? speedMps,
    Expression<double>? bearingDeg,
    Expression<double>? chainageM,
    Expression<double>? crossTrackM,
    Expression<DateTime>? recordedAt,
    Expression<bool>? accepted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (journeyId != null) 'journey_id': journeyId,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyM != null) 'accuracy_m': accuracyM,
      if (speedMps != null) 'speed_mps': speedMps,
      if (bearingDeg != null) 'bearing_deg': bearingDeg,
      if (chainageM != null) 'chainage_m': chainageM,
      if (crossTrackM != null) 'cross_track_m': crossTrackM,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (accepted != null) 'accepted': accepted,
    });
  }

  PositionLogCompanion copyWith({
    Value<int>? id,
    Value<String>? journeyId,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double>? accuracyM,
    Value<double?>? speedMps,
    Value<double?>? bearingDeg,
    Value<double?>? chainageM,
    Value<double?>? crossTrackM,
    Value<DateTime>? recordedAt,
    Value<bool>? accepted,
  }) {
    return PositionLogCompanion(
      id: id ?? this.id,
      journeyId: journeyId ?? this.journeyId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyM: accuracyM ?? this.accuracyM,
      speedMps: speedMps ?? this.speedMps,
      bearingDeg: bearingDeg ?? this.bearingDeg,
      chainageM: chainageM ?? this.chainageM,
      crossTrackM: crossTrackM ?? this.crossTrackM,
      recordedAt: recordedAt ?? this.recordedAt,
      accepted: accepted ?? this.accepted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (journeyId.present) {
      map['journey_id'] = Variable<String>(journeyId.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyM.present) {
      map['accuracy_m'] = Variable<double>(accuracyM.value);
    }
    if (speedMps.present) {
      map['speed_mps'] = Variable<double>(speedMps.value);
    }
    if (bearingDeg.present) {
      map['bearing_deg'] = Variable<double>(bearingDeg.value);
    }
    if (chainageM.present) {
      map['chainage_m'] = Variable<double>(chainageM.value);
    }
    if (crossTrackM.present) {
      map['cross_track_m'] = Variable<double>(crossTrackM.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (accepted.present) {
      map['accepted'] = Variable<bool>(accepted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PositionLogCompanion(')
          ..write('id: $id, ')
          ..write('journeyId: $journeyId, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyM: $accuracyM, ')
          ..write('speedMps: $speedMps, ')
          ..write('bearingDeg: $bearingDeg, ')
          ..write('chainageM: $chainageM, ')
          ..write('crossTrackM: $crossTrackM, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('accepted: $accepted')
          ..write(')'))
        .toString();
  }
}

class $OfflineRegionsTable extends OfflineRegions
    with TableInfo<$OfflineRegionsTable, OfflineRegionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineRegionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packageVersionMeta = const VerificationMeta(
    'packageVersion',
  );
  @override
  late final GeneratedColumn<String> packageVersion = GeneratedColumn<String>(
    'package_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maplibreRegionIdMeta = const VerificationMeta(
    'maplibreRegionId',
  );
  @override
  late final GeneratedColumn<int> maplibreRegionId = GeneratedColumn<int>(
    'maplibre_region_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (status IN (\'QUEUED\', \'DOWNLOADING\', \'COMPLETE\', \'FAILED\'))',
  );
  static const VerificationMeta _completedResourcesMeta =
      const VerificationMeta('completedResources');
  @override
  late final GeneratedColumn<int> completedResources = GeneratedColumn<int>(
    'completed_resources',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _requiredResourcesMeta = const VerificationMeta(
    'requiredResources',
  );
  @override
  late final GeneratedColumn<int> requiredResources = GeneratedColumn<int>(
    'required_resources',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    routeId,
    packageVersion,
    maplibreRegionId,
    status,
    completedResources,
    requiredResources,
    bytes,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_regions';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineRegionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('package_version')) {
      context.handle(
        _packageVersionMeta,
        packageVersion.isAcceptableOrUnknown(
          data['package_version']!,
          _packageVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageVersionMeta);
    }
    if (data.containsKey('maplibre_region_id')) {
      context.handle(
        _maplibreRegionIdMeta,
        maplibreRegionId.isAcceptableOrUnknown(
          data['maplibre_region_id']!,
          _maplibreRegionIdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('completed_resources')) {
      context.handle(
        _completedResourcesMeta,
        completedResources.isAcceptableOrUnknown(
          data['completed_resources']!,
          _completedResourcesMeta,
        ),
      );
    }
    if (data.containsKey('required_resources')) {
      context.handle(
        _requiredResourcesMeta,
        requiredResources.isAcceptableOrUnknown(
          data['required_resources']!,
          _requiredResourcesMeta,
        ),
      );
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OfflineRegionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineRegionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      packageVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_version'],
      )!,
      maplibreRegionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}maplibre_region_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      completedResources: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_resources'],
      )!,
      requiredResources: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}required_resources'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bytes'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OfflineRegionsTable createAlias(String alias) {
    return $OfflineRegionsTable(attachedDatabase, alias);
  }
}

class OfflineRegionRow extends DataClass
    implements Insertable<OfflineRegionRow> {
  final String id;
  final String routeId;
  final String packageVersion;
  final int? maplibreRegionId;
  final String status;
  final int completedResources;
  final int requiredResources;
  final int bytes;
  final DateTime updatedAt;
  const OfflineRegionRow({
    required this.id,
    required this.routeId,
    required this.packageVersion,
    this.maplibreRegionId,
    required this.status,
    required this.completedResources,
    required this.requiredResources,
    required this.bytes,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['route_id'] = Variable<String>(routeId);
    map['package_version'] = Variable<String>(packageVersion);
    if (!nullToAbsent || maplibreRegionId != null) {
      map['maplibre_region_id'] = Variable<int>(maplibreRegionId);
    }
    map['status'] = Variable<String>(status);
    map['completed_resources'] = Variable<int>(completedResources);
    map['required_resources'] = Variable<int>(requiredResources);
    map['bytes'] = Variable<int>(bytes);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OfflineRegionsCompanion toCompanion(bool nullToAbsent) {
    return OfflineRegionsCompanion(
      id: Value(id),
      routeId: Value(routeId),
      packageVersion: Value(packageVersion),
      maplibreRegionId: maplibreRegionId == null && nullToAbsent
          ? const Value.absent()
          : Value(maplibreRegionId),
      status: Value(status),
      completedResources: Value(completedResources),
      requiredResources: Value(requiredResources),
      bytes: Value(bytes),
      updatedAt: Value(updatedAt),
    );
  }

  factory OfflineRegionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineRegionRow(
      id: serializer.fromJson<String>(json['id']),
      routeId: serializer.fromJson<String>(json['routeId']),
      packageVersion: serializer.fromJson<String>(json['packageVersion']),
      maplibreRegionId: serializer.fromJson<int?>(json['maplibreRegionId']),
      status: serializer.fromJson<String>(json['status']),
      completedResources: serializer.fromJson<int>(json['completedResources']),
      requiredResources: serializer.fromJson<int>(json['requiredResources']),
      bytes: serializer.fromJson<int>(json['bytes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routeId': serializer.toJson<String>(routeId),
      'packageVersion': serializer.toJson<String>(packageVersion),
      'maplibreRegionId': serializer.toJson<int?>(maplibreRegionId),
      'status': serializer.toJson<String>(status),
      'completedResources': serializer.toJson<int>(completedResources),
      'requiredResources': serializer.toJson<int>(requiredResources),
      'bytes': serializer.toJson<int>(bytes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  OfflineRegionRow copyWith({
    String? id,
    String? routeId,
    String? packageVersion,
    Value<int?> maplibreRegionId = const Value.absent(),
    String? status,
    int? completedResources,
    int? requiredResources,
    int? bytes,
    DateTime? updatedAt,
  }) => OfflineRegionRow(
    id: id ?? this.id,
    routeId: routeId ?? this.routeId,
    packageVersion: packageVersion ?? this.packageVersion,
    maplibreRegionId: maplibreRegionId.present
        ? maplibreRegionId.value
        : this.maplibreRegionId,
    status: status ?? this.status,
    completedResources: completedResources ?? this.completedResources,
    requiredResources: requiredResources ?? this.requiredResources,
    bytes: bytes ?? this.bytes,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OfflineRegionRow copyWithCompanion(OfflineRegionsCompanion data) {
    return OfflineRegionRow(
      id: data.id.present ? data.id.value : this.id,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      packageVersion: data.packageVersion.present
          ? data.packageVersion.value
          : this.packageVersion,
      maplibreRegionId: data.maplibreRegionId.present
          ? data.maplibreRegionId.value
          : this.maplibreRegionId,
      status: data.status.present ? data.status.value : this.status,
      completedResources: data.completedResources.present
          ? data.completedResources.value
          : this.completedResources,
      requiredResources: data.requiredResources.present
          ? data.requiredResources.value
          : this.requiredResources,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineRegionRow(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('packageVersion: $packageVersion, ')
          ..write('maplibreRegionId: $maplibreRegionId, ')
          ..write('status: $status, ')
          ..write('completedResources: $completedResources, ')
          ..write('requiredResources: $requiredResources, ')
          ..write('bytes: $bytes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    routeId,
    packageVersion,
    maplibreRegionId,
    status,
    completedResources,
    requiredResources,
    bytes,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineRegionRow &&
          other.id == this.id &&
          other.routeId == this.routeId &&
          other.packageVersion == this.packageVersion &&
          other.maplibreRegionId == this.maplibreRegionId &&
          other.status == this.status &&
          other.completedResources == this.completedResources &&
          other.requiredResources == this.requiredResources &&
          other.bytes == this.bytes &&
          other.updatedAt == this.updatedAt);
}

class OfflineRegionsCompanion extends UpdateCompanion<OfflineRegionRow> {
  final Value<String> id;
  final Value<String> routeId;
  final Value<String> packageVersion;
  final Value<int?> maplibreRegionId;
  final Value<String> status;
  final Value<int> completedResources;
  final Value<int> requiredResources;
  final Value<int> bytes;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const OfflineRegionsCompanion({
    this.id = const Value.absent(),
    this.routeId = const Value.absent(),
    this.packageVersion = const Value.absent(),
    this.maplibreRegionId = const Value.absent(),
    this.status = const Value.absent(),
    this.completedResources = const Value.absent(),
    this.requiredResources = const Value.absent(),
    this.bytes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OfflineRegionsCompanion.insert({
    required String id,
    required String routeId,
    required String packageVersion,
    this.maplibreRegionId = const Value.absent(),
    required String status,
    this.completedResources = const Value.absent(),
    this.requiredResources = const Value.absent(),
    this.bytes = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       routeId = Value(routeId),
       packageVersion = Value(packageVersion),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<OfflineRegionRow> custom({
    Expression<String>? id,
    Expression<String>? routeId,
    Expression<String>? packageVersion,
    Expression<int>? maplibreRegionId,
    Expression<String>? status,
    Expression<int>? completedResources,
    Expression<int>? requiredResources,
    Expression<int>? bytes,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routeId != null) 'route_id': routeId,
      if (packageVersion != null) 'package_version': packageVersion,
      if (maplibreRegionId != null) 'maplibre_region_id': maplibreRegionId,
      if (status != null) 'status': status,
      if (completedResources != null) 'completed_resources': completedResources,
      if (requiredResources != null) 'required_resources': requiredResources,
      if (bytes != null) 'bytes': bytes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OfflineRegionsCompanion copyWith({
    Value<String>? id,
    Value<String>? routeId,
    Value<String>? packageVersion,
    Value<int?>? maplibreRegionId,
    Value<String>? status,
    Value<int>? completedResources,
    Value<int>? requiredResources,
    Value<int>? bytes,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return OfflineRegionsCompanion(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      packageVersion: packageVersion ?? this.packageVersion,
      maplibreRegionId: maplibreRegionId ?? this.maplibreRegionId,
      status: status ?? this.status,
      completedResources: completedResources ?? this.completedResources,
      requiredResources: requiredResources ?? this.requiredResources,
      bytes: bytes ?? this.bytes,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (packageVersion.present) {
      map['package_version'] = Variable<String>(packageVersion.value);
    }
    if (maplibreRegionId.present) {
      map['maplibre_region_id'] = Variable<int>(maplibreRegionId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (completedResources.present) {
      map['completed_resources'] = Variable<int>(completedResources.value);
    }
    if (requiredResources.present) {
      map['required_resources'] = Variable<int>(requiredResources.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineRegionsCompanion(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('packageVersion: $packageVersion, ')
          ..write('maplibreRegionId: $maplibreRegionId, ')
          ..write('status: $status, ')
          ..write('completedResources: $completedResources, ')
          ..write('requiredResources: $requiredResources, ')
          ..write('bytes: $bytes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomRoutesTable extends CustomRoutes
    with TableInfo<$CustomRoutesTable, CustomRouteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomRoutesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _routeIdMeta = const VerificationMeta(
    'routeId',
  );
  @override
  late final GeneratedColumn<String> routeId = GeneratedColumn<String>(
    'route_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _draftJsonMeta = const VerificationMeta(
    'draftJson',
  );
  @override
  late final GeneratedColumn<String> draftJson = GeneratedColumn<String>(
    'draft_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _geometryGeoJsonMeta = const VerificationMeta(
    'geometryGeoJson',
  );
  @override
  late final GeneratedColumn<String> geometryGeoJson = GeneratedColumn<String>(
    'geometry_geo_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    routeId,
    name,
    draftJson,
    geometryGeoJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_routes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomRouteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('route_id')) {
      context.handle(
        _routeIdMeta,
        routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('draft_json')) {
      context.handle(
        _draftJsonMeta,
        draftJson.isAcceptableOrUnknown(data['draft_json']!, _draftJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_draftJsonMeta);
    }
    if (data.containsKey('geometry_geo_json')) {
      context.handle(
        _geometryGeoJsonMeta,
        geometryGeoJson.isAcceptableOrUnknown(
          data['geometry_geo_json']!,
          _geometryGeoJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_geometryGeoJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {routeId};
  @override
  CustomRouteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomRouteRow(
      routeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}route_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      draftJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}draft_json'],
      )!,
      geometryGeoJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}geometry_geo_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CustomRoutesTable createAlias(String alias) {
    return $CustomRoutesTable(attachedDatabase, alias);
  }
}

class CustomRouteRow extends DataClass implements Insertable<CustomRouteRow> {
  final String routeId;
  final String name;
  final String draftJson;
  final String geometryGeoJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CustomRouteRow({
    required this.routeId,
    required this.name,
    required this.draftJson,
    required this.geometryGeoJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['route_id'] = Variable<String>(routeId);
    map['name'] = Variable<String>(name);
    map['draft_json'] = Variable<String>(draftJson);
    map['geometry_geo_json'] = Variable<String>(geometryGeoJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomRoutesCompanion toCompanion(bool nullToAbsent) {
    return CustomRoutesCompanion(
      routeId: Value(routeId),
      name: Value(name),
      draftJson: Value(draftJson),
      geometryGeoJson: Value(geometryGeoJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CustomRouteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomRouteRow(
      routeId: serializer.fromJson<String>(json['routeId']),
      name: serializer.fromJson<String>(json['name']),
      draftJson: serializer.fromJson<String>(json['draftJson']),
      geometryGeoJson: serializer.fromJson<String>(json['geometryGeoJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'routeId': serializer.toJson<String>(routeId),
      'name': serializer.toJson<String>(name),
      'draftJson': serializer.toJson<String>(draftJson),
      'geometryGeoJson': serializer.toJson<String>(geometryGeoJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CustomRouteRow copyWith({
    String? routeId,
    String? name,
    String? draftJson,
    String? geometryGeoJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CustomRouteRow(
    routeId: routeId ?? this.routeId,
    name: name ?? this.name,
    draftJson: draftJson ?? this.draftJson,
    geometryGeoJson: geometryGeoJson ?? this.geometryGeoJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CustomRouteRow copyWithCompanion(CustomRoutesCompanion data) {
    return CustomRouteRow(
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      name: data.name.present ? data.name.value : this.name,
      draftJson: data.draftJson.present ? data.draftJson.value : this.draftJson,
      geometryGeoJson: data.geometryGeoJson.present
          ? data.geometryGeoJson.value
          : this.geometryGeoJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomRouteRow(')
          ..write('routeId: $routeId, ')
          ..write('name: $name, ')
          ..write('draftJson: $draftJson, ')
          ..write('geometryGeoJson: $geometryGeoJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    routeId,
    name,
    draftJson,
    geometryGeoJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomRouteRow &&
          other.routeId == this.routeId &&
          other.name == this.name &&
          other.draftJson == this.draftJson &&
          other.geometryGeoJson == this.geometryGeoJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CustomRoutesCompanion extends UpdateCompanion<CustomRouteRow> {
  final Value<String> routeId;
  final Value<String> name;
  final Value<String> draftJson;
  final Value<String> geometryGeoJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CustomRoutesCompanion({
    this.routeId = const Value.absent(),
    this.name = const Value.absent(),
    this.draftJson = const Value.absent(),
    this.geometryGeoJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomRoutesCompanion.insert({
    required String routeId,
    required String name,
    required String draftJson,
    required String geometryGeoJson,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : routeId = Value(routeId),
       name = Value(name),
       draftJson = Value(draftJson),
       geometryGeoJson = Value(geometryGeoJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CustomRouteRow> custom({
    Expression<String>? routeId,
    Expression<String>? name,
    Expression<String>? draftJson,
    Expression<String>? geometryGeoJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (routeId != null) 'route_id': routeId,
      if (name != null) 'name': name,
      if (draftJson != null) 'draft_json': draftJson,
      if (geometryGeoJson != null) 'geometry_geo_json': geometryGeoJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomRoutesCompanion copyWith({
    Value<String>? routeId,
    Value<String>? name,
    Value<String>? draftJson,
    Value<String>? geometryGeoJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CustomRoutesCompanion(
      routeId: routeId ?? this.routeId,
      name: name ?? this.name,
      draftJson: draftJson ?? this.draftJson,
      geometryGeoJson: geometryGeoJson ?? this.geometryGeoJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (routeId.present) {
      map['route_id'] = Variable<String>(routeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (draftJson.present) {
      map['draft_json'] = Variable<String>(draftJson.value);
    }
    if (geometryGeoJson.present) {
      map['geometry_geo_json'] = Variable<String>(geometryGeoJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomRoutesCompanion(')
          ..write('routeId: $routeId, ')
          ..write('name: $name, ')
          ..write('draftJson: $draftJson, ')
          ..write('geometryGeoJson: $geometryGeoJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  const AppSettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingRow copyWith({String? key, String? value}) =>
      AppSettingRow(key: key ?? this.key, value: value ?? this.value);
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $JourneysTable journeys = $JourneysTable(this);
  late final $JourneyStopsTable journeyStops = $JourneyStopsTable(this);
  late final $NotificationEventsTable notificationEvents =
      $NotificationEventsTable(this);
  late final $StopEventsTable stopEvents = $StopEventsTable(this);
  late final $PositionLogTable positionLog = $PositionLogTable(this);
  late final $OfflineRegionsTable offlineRegions = $OfflineRegionsTable(this);
  late final $CustomRoutesTable customRoutes = $CustomRoutesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    journeys,
    journeyStops,
    notificationEvents,
    stopEvents,
    positionLog,
    offlineRegions,
    customRoutes,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journeys',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('journey_stops', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journeys',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('notification_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journeys',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('stop_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'journeys',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('position_log', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$JourneysTableCreateCompanionBuilder = JourneysCompanion Function({
  required String id,
  required String routeId,
  required String routeVersion,
  required String stopsVersion,
  required String status,
  required DateTime startedAt,
  Value<DateTime?> pausedAt,
  Value<DateTime?> endedAt,
  Value<double> lastChainageM,
  Value<double> distanceTravelledM,
  Value<int> rowid,
});
typedef $$JourneysTableUpdateCompanionBuilder = JourneysCompanion Function({
  Value<String> id,
  Value<String> routeId,
  Value<String> routeVersion,
  Value<String> stopsVersion,
  Value<String> status,
  Value<DateTime> startedAt,
  Value<DateTime?> pausedAt,
  Value<DateTime?> endedAt,
  Value<double> lastChainageM,
  Value<double> distanceTravelledM,
  Value<int> rowid,
});

final class $$JourneysTableReferences
    extends BaseReferences<_$AppDatabase, $JourneysTable, JourneyRow> {
  $$JourneysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$JourneyStopsTable, List<JourneyStopRow>>
  _journeyStopsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.journeyStops,
    aliasName: 'journeys__id__journey_stops__journey_id',
  );

  $$JourneyStopsTableProcessedTableManager get journeyStopsRefs {
    final manager = $$JourneyStopsTableTableManager(
      $_db,
      $_db.journeyStops,
    ).filter((f) => f.journeyId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_journeyStopsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $NotificationEventsTable,
    List<NotificationEventRow>
  >
  _notificationEventsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.notificationEvents,
        aliasName: 'journeys__id__notification_events__journey_id',
      );

  $$NotificationEventsTableProcessedTableManager get notificationEventsRefs {
    final manager = $$NotificationEventsTableTableManager(
      $_db,
      $_db.notificationEvents,
    ).filter((f) => f.journeyId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _notificationEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StopEventsTable, List<StopEventRow>>
  _stopEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stopEvents,
    aliasName: 'journeys__id__stop_events__journey_id',
  );

  $$StopEventsTableProcessedTableManager get stopEventsRefs {
    final manager = $$StopEventsTableTableManager(
      $_db,
      $_db.stopEvents,
    ).filter((f) => f.journeyId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stopEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PositionLogTable, List<PositionLogRow>>
  _positionLogRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.positionLog,
    aliasName: 'journeys__id__position_log__journey_id',
  );

  $$PositionLogTableProcessedTableManager get positionLogRefs {
    final manager = $$PositionLogTableTableManager(
      $_db,
      $_db.positionLog,
    ).filter((f) => f.journeyId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_positionLogRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$JourneysTableFilterComposer
    extends Composer<_$AppDatabase, $JourneysTable> {
  $$JourneysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeVersion => $composableBuilder(
    column: $table.routeVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stopsVersion => $composableBuilder(
    column: $table.stopsVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastChainageM => $composableBuilder(
    column: $table.lastChainageM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceTravelledM => $composableBuilder(
    column: $table.distanceTravelledM,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> journeyStopsRefs(
    Expression<bool> Function($$JourneyStopsTableFilterComposer f) f,
  ) {
    final $$JourneyStopsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.journeyStops,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneyStopsTableFilterComposer(
            $db: $db,
            $table: $db.journeyStops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notificationEventsRefs(
    Expression<bool> Function($$NotificationEventsTableFilterComposer f) f,
  ) {
    final $$NotificationEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notificationEvents,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotificationEventsTableFilterComposer(
            $db: $db,
            $table: $db.notificationEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stopEventsRefs(
    Expression<bool> Function($$StopEventsTableFilterComposer f) f,
  ) {
    final $$StopEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stopEvents,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopEventsTableFilterComposer(
            $db: $db,
            $table: $db.stopEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> positionLogRefs(
    Expression<bool> Function($$PositionLogTableFilterComposer f) f,
  ) {
    final $$PositionLogTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.positionLog,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionLogTableFilterComposer(
            $db: $db,
            $table: $db.positionLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JourneysTableOrderingComposer
    extends Composer<_$AppDatabase, $JourneysTable> {
  $$JourneysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeVersion => $composableBuilder(
    column: $table.routeVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stopsVersion => $composableBuilder(
    column: $table.stopsVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastChainageM => $composableBuilder(
    column: $table.lastChainageM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceTravelledM => $composableBuilder(
    column: $table.distanceTravelledM,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JourneysTableAnnotationComposer
    extends Composer<_$AppDatabase, $JourneysTable> {
  $$JourneysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get routeVersion => $composableBuilder(
    column: $table.routeVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stopsVersion => $composableBuilder(
    column: $table.stopsVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<double> get lastChainageM => $composableBuilder(
    column: $table.lastChainageM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceTravelledM => $composableBuilder(
    column: $table.distanceTravelledM,
    builder: (column) => column,
  );

  Expression<T> journeyStopsRefs<T extends Object>(
    Expression<T> Function($$JourneyStopsTableAnnotationComposer a) f,
  ) {
    final $$JourneyStopsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.journeyStops,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneyStopsTableAnnotationComposer(
            $db: $db,
            $table: $db.journeyStops,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notificationEventsRefs<T extends Object>(
    Expression<T> Function($$NotificationEventsTableAnnotationComposer a) f,
  ) {
    final $$NotificationEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationEvents,
          getReferencedColumn: (t) => t.journeyId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> stopEventsRefs<T extends Object>(
    Expression<T> Function($$StopEventsTableAnnotationComposer a) f,
  ) {
    final $$StopEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stopEvents,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StopEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.stopEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> positionLogRefs<T extends Object>(
    Expression<T> Function($$PositionLogTableAnnotationComposer a) f,
  ) {
    final $$PositionLogTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.positionLog,
      getReferencedColumn: (t) => t.journeyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionLogTableAnnotationComposer(
            $db: $db,
            $table: $db.positionLog,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$JourneysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JourneysTable,
          JourneyRow,
          $$JourneysTableFilterComposer,
          $$JourneysTableOrderingComposer,
          $$JourneysTableAnnotationComposer,
          $$JourneysTableCreateCompanionBuilder,
          $$JourneysTableUpdateCompanionBuilder,
          (JourneyRow, $$JourneysTableReferences),
          JourneyRow,
          PrefetchHooks Function({
            bool journeyStopsRefs,
            bool notificationEventsRefs,
            bool stopEventsRefs,
            bool positionLogRefs,
          })
        > {
  $$JourneysTableTableManager(_$AppDatabase db, $JourneysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JourneysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JourneysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JourneysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String> routeVersion = const Value.absent(),
                Value<String> stopsVersion = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<double> lastChainageM = const Value.absent(),
                Value<double> distanceTravelledM = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JourneysCompanion(
                id: id,
                routeId: routeId,
                routeVersion: routeVersion,
                stopsVersion: stopsVersion,
                status: status,
                startedAt: startedAt,
                pausedAt: pausedAt,
                endedAt: endedAt,
                lastChainageM: lastChainageM,
                distanceTravelledM: distanceTravelledM,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routeId,
                required String routeVersion,
                required String stopsVersion,
                required String status,
                required DateTime startedAt,
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<double> lastChainageM = const Value.absent(),
                Value<double> distanceTravelledM = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JourneysCompanion.insert(
                id: id,
                routeId: routeId,
                routeVersion: routeVersion,
                stopsVersion: stopsVersion,
                status: status,
                startedAt: startedAt,
                pausedAt: pausedAt,
                endedAt: endedAt,
                lastChainageM: lastChainageM,
                distanceTravelledM: distanceTravelledM,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JourneysTable, JourneyRow>(table),
                  $$JourneysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                journeyStopsRefs = false,
                notificationEventsRefs = false,
                stopEventsRefs = false,
                positionLogRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (journeyStopsRefs) db.journeyStops,
                    if (notificationEventsRefs) db.notificationEvents,
                    if (stopEventsRefs) db.stopEvents,
                    if (positionLogRefs) db.positionLog,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (journeyStopsRefs)
                        await $_getPrefetchedDataByColumns<
                          JourneyRow,
                          $JourneysTable,
                          JourneyStopRow,
                          $JourneyStopsTable
                        >(
                          currentTable: table,
                          referencedTable: $$JourneysTableReferences
                              ._journeyStopsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JourneysTableReferences(
                                db,
                                table,
                                p0,
                              ).journeyStopsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'journey_id',
                          typedResults: items,
                        ),
                      if (notificationEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          JourneyRow,
                          $JourneysTable,
                          NotificationEventRow,
                          $NotificationEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$JourneysTableReferences
                              ._notificationEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JourneysTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'journey_id',
                          typedResults: items,
                        ),
                      if (stopEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          JourneyRow,
                          $JourneysTable,
                          StopEventRow,
                          $StopEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$JourneysTableReferences
                              ._stopEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JourneysTableReferences(
                                db,
                                table,
                                p0,
                              ).stopEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'journey_id',
                          typedResults: items,
                        ),
                      if (positionLogRefs)
                        await $_getPrefetchedDataByColumns<
                          JourneyRow,
                          $JourneysTable,
                          PositionLogRow,
                          $PositionLogTable
                        >(
                          currentTable: table,
                          referencedTable: $$JourneysTableReferences
                              ._positionLogRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$JourneysTableReferences(
                                db,
                                table,
                                p0,
                              ).positionLogRefs,
                          currentColumn: 'id',
                          referencedColumn: 'journey_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$JourneysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JourneysTable,
      JourneyRow,
      $$JourneysTableFilterComposer,
      $$JourneysTableOrderingComposer,
      $$JourneysTableAnnotationComposer,
      $$JourneysTableCreateCompanionBuilder,
      $$JourneysTableUpdateCompanionBuilder,
      (JourneyRow, $$JourneysTableReferences),
      JourneyRow,
      PrefetchHooks Function({
        bool journeyStopsRefs,
        bool notificationEventsRefs,
        bool stopEventsRefs,
        bool positionLogRefs,
      })
    >;
typedef $$JourneyStopsTableCreateCompanionBuilder =
    JourneyStopsCompanion Function({
      required String journeyId,
      required String stopId,
      required int sequence,
      required double stopChainageM,
      required String state,
      Value<DateTime?> notifiedAt,
      Value<DateTime?> arrivedAt,
      Value<DateTime?> completedAt,
      Value<String?> skippedReason,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$JourneyStopsTableUpdateCompanionBuilder =
    JourneyStopsCompanion Function({
      Value<String> journeyId,
      Value<String> stopId,
      Value<int> sequence,
      Value<double> stopChainageM,
      Value<String> state,
      Value<DateTime?> notifiedAt,
      Value<DateTime?> arrivedAt,
      Value<DateTime?> completedAt,
      Value<String?> skippedReason,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$JourneyStopsTableReferences
    extends BaseReferences<_$AppDatabase, $JourneyStopsTable, JourneyStopRow> {
  $$JourneyStopsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JourneysTable _journeyIdTable(_$AppDatabase db) =>
      db.journeys.createAlias('journey_stops__journey_id__journeys__id');

  $$JourneysTableProcessedTableManager get journeyId {
    final $_column = $_itemColumn<String>('journey_id')!;

    final manager = $$JourneysTableTableManager(
      $_db,
      $_db.journeys,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_journeyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$JourneyStopsTableFilterComposer
    extends Composer<_$AppDatabase, $JourneyStopsTable> {
  $$JourneyStopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stopChainageM => $composableBuilder(
    column: $table.stopChainageM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get arrivedAt => $composableBuilder(
    column: $table.arrivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skippedReason => $composableBuilder(
    column: $table.skippedReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JourneysTableFilterComposer get journeyId {
    final $$JourneysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableFilterComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JourneyStopsTableOrderingComposer
    extends Composer<_$AppDatabase, $JourneyStopsTable> {
  $$JourneyStopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stopChainageM => $composableBuilder(
    column: $table.stopChainageM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get arrivedAt => $composableBuilder(
    column: $table.arrivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skippedReason => $composableBuilder(
    column: $table.skippedReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JourneysTableOrderingComposer get journeyId {
    final $$JourneysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableOrderingComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JourneyStopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JourneyStopsTable> {
  $$JourneyStopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stopId =>
      $composableBuilder(column: $table.stopId, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<double> get stopChainageM => $composableBuilder(
    column: $table.stopChainageM,
    builder: (column) => column,
  );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<DateTime> get notifiedAt => $composableBuilder(
    column: $table.notifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get arrivedAt =>
      $composableBuilder(column: $table.arrivedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get skippedReason => $composableBuilder(
    column: $table.skippedReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$JourneysTableAnnotationComposer get journeyId {
    final $$JourneysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableAnnotationComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$JourneyStopsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JourneyStopsTable,
          JourneyStopRow,
          $$JourneyStopsTableFilterComposer,
          $$JourneyStopsTableOrderingComposer,
          $$JourneyStopsTableAnnotationComposer,
          $$JourneyStopsTableCreateCompanionBuilder,
          $$JourneyStopsTableUpdateCompanionBuilder,
          (JourneyStopRow, $$JourneyStopsTableReferences),
          JourneyStopRow,
          PrefetchHooks Function({bool journeyId})
        > {
  $$JourneyStopsTableTableManager(_$AppDatabase db, $JourneyStopsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JourneyStopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JourneyStopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JourneyStopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> journeyId = const Value.absent(),
                Value<String> stopId = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<double> stopChainageM = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<DateTime?> notifiedAt = const Value.absent(),
                Value<DateTime?> arrivedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> skippedReason = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JourneyStopsCompanion(
                journeyId: journeyId,
                stopId: stopId,
                sequence: sequence,
                stopChainageM: stopChainageM,
                state: state,
                notifiedAt: notifiedAt,
                arrivedAt: arrivedAt,
                completedAt: completedAt,
                skippedReason: skippedReason,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String journeyId,
                required String stopId,
                required int sequence,
                required double stopChainageM,
                required String state,
                Value<DateTime?> notifiedAt = const Value.absent(),
                Value<DateTime?> arrivedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> skippedReason = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => JourneyStopsCompanion.insert(
                journeyId: journeyId,
                stopId: stopId,
                sequence: sequence,
                stopChainageM: stopChainageM,
                state: state,
                notifiedAt: notifiedAt,
                arrivedAt: arrivedAt,
                completedAt: completedAt,
                skippedReason: skippedReason,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JourneyStopsTable, JourneyStopRow>(table),
                  $$JourneyStopsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({journeyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (journeyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.journeyId,
                        referencedTable: $$JourneyStopsTableReferences
                            ._journeyIdTable(db),
                        referencedColumn: $$JourneyStopsTableReferences
                            ._journeyIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$JourneyStopsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JourneyStopsTable,
      JourneyStopRow,
      $$JourneyStopsTableFilterComposer,
      $$JourneyStopsTableOrderingComposer,
      $$JourneyStopsTableAnnotationComposer,
      $$JourneyStopsTableCreateCompanionBuilder,
      $$JourneyStopsTableUpdateCompanionBuilder,
      (JourneyStopRow, $$JourneyStopsTableReferences),
      JourneyStopRow,
      PrefetchHooks Function({bool journeyId})
    >;
typedef $$NotificationEventsTableCreateCompanionBuilder =
    NotificationEventsCompanion Function({
      required String id,
      required String journeyId,
      required String routeId,
      Value<String?> stopId,
      required String type,
      required String title,
      required String body,
      Value<double?> distanceAlongRouteM,
      Value<double?> fixAccuracyM,
      required DateTime createdAt,
      Value<DateTime?> tappedAt,
      Value<int> rowid,
    });
typedef $$NotificationEventsTableUpdateCompanionBuilder =
    NotificationEventsCompanion Function({
      Value<String> id,
      Value<String> journeyId,
      Value<String> routeId,
      Value<String?> stopId,
      Value<String> type,
      Value<String> title,
      Value<String> body,
      Value<double?> distanceAlongRouteM,
      Value<double?> fixAccuracyM,
      Value<DateTime> createdAt,
      Value<DateTime?> tappedAt,
      Value<int> rowid,
    });

final class $$NotificationEventsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $NotificationEventsTable,
          NotificationEventRow
        > {
  $$NotificationEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $JourneysTable _journeyIdTable(_$AppDatabase db) =>
      db.journeys.createAlias('notification_events__journey_id__journeys__id');

  $$JourneysTableProcessedTableManager get journeyId {
    final $_column = $_itemColumn<String>('journey_id')!;

    final manager = $$JourneysTableTableManager(
      $_db,
      $_db.journeys,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_journeyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NotificationEventsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationEventsTable> {
  $$NotificationEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceAlongRouteM => $composableBuilder(
    column: $table.distanceAlongRouteM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fixAccuracyM => $composableBuilder(
    column: $table.fixAccuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tappedAt => $composableBuilder(
    column: $table.tappedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JourneysTableFilterComposer get journeyId {
    final $$JourneysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableFilterComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationEventsTable> {
  $$NotificationEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceAlongRouteM => $composableBuilder(
    column: $table.distanceAlongRouteM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fixAccuracyM => $composableBuilder(
    column: $table.fixAccuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tappedAt => $composableBuilder(
    column: $table.tappedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JourneysTableOrderingComposer get journeyId {
    final $$JourneysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableOrderingComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationEventsTable> {
  $$NotificationEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get stopId =>
      $composableBuilder(column: $table.stopId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<double> get distanceAlongRouteM => $composableBuilder(
    column: $table.distanceAlongRouteM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fixAccuracyM => $composableBuilder(
    column: $table.fixAccuracyM,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get tappedAt =>
      $composableBuilder(column: $table.tappedAt, builder: (column) => column);

  $$JourneysTableAnnotationComposer get journeyId {
    final $$JourneysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableAnnotationComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationEventsTable,
          NotificationEventRow,
          $$NotificationEventsTableFilterComposer,
          $$NotificationEventsTableOrderingComposer,
          $$NotificationEventsTableAnnotationComposer,
          $$NotificationEventsTableCreateCompanionBuilder,
          $$NotificationEventsTableUpdateCompanionBuilder,
          (NotificationEventRow, $$NotificationEventsTableReferences),
          NotificationEventRow,
          PrefetchHooks Function({bool journeyId})
        > {
  $$NotificationEventsTableTableManager(
    _$AppDatabase db,
    $NotificationEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> journeyId = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String?> stopId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<double?> distanceAlongRouteM = const Value.absent(),
                Value<double?> fixAccuracyM = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> tappedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationEventsCompanion(
                id: id,
                journeyId: journeyId,
                routeId: routeId,
                stopId: stopId,
                type: type,
                title: title,
                body: body,
                distanceAlongRouteM: distanceAlongRouteM,
                fixAccuracyM: fixAccuracyM,
                createdAt: createdAt,
                tappedAt: tappedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String journeyId,
                required String routeId,
                Value<String?> stopId = const Value.absent(),
                required String type,
                required String title,
                required String body,
                Value<double?> distanceAlongRouteM = const Value.absent(),
                Value<double?> fixAccuracyM = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> tappedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationEventsCompanion.insert(
                id: id,
                journeyId: journeyId,
                routeId: routeId,
                stopId: stopId,
                type: type,
                title: title,
                body: body,
                distanceAlongRouteM: distanceAlongRouteM,
                fixAccuracyM: fixAccuracyM,
                createdAt: createdAt,
                tappedAt: tappedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotificationEventsTable, NotificationEventRow>(
                    table,
                  ),
                  $$NotificationEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({journeyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (journeyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.journeyId,
                        referencedTable: $$NotificationEventsTableReferences
                            ._journeyIdTable(db),
                        referencedColumn: $$NotificationEventsTableReferences
                            ._journeyIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$NotificationEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationEventsTable,
      NotificationEventRow,
      $$NotificationEventsTableFilterComposer,
      $$NotificationEventsTableOrderingComposer,
      $$NotificationEventsTableAnnotationComposer,
      $$NotificationEventsTableCreateCompanionBuilder,
      $$NotificationEventsTableUpdateCompanionBuilder,
      (NotificationEventRow, $$NotificationEventsTableReferences),
      NotificationEventRow,
      PrefetchHooks Function({bool journeyId})
    >;
typedef $$StopEventsTableCreateCompanionBuilder = StopEventsCompanion Function({
  Value<int> id,
  required String journeyId,
  required String stopId,
  required String fromState,
  required String toState,
  required String trigger,
  required DateTime createdAt,
});
typedef $$StopEventsTableUpdateCompanionBuilder = StopEventsCompanion Function({
  Value<int> id,
  Value<String> journeyId,
  Value<String> stopId,
  Value<String> fromState,
  Value<String> toState,
  Value<String> trigger,
  Value<DateTime> createdAt,
});

final class $$StopEventsTableReferences
    extends BaseReferences<_$AppDatabase, $StopEventsTable, StopEventRow> {
  $$StopEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JourneysTable _journeyIdTable(_$AppDatabase db) =>
      db.journeys.createAlias('stop_events__journey_id__journeys__id');

  $$JourneysTableProcessedTableManager get journeyId {
    final $_column = $_itemColumn<String>('journey_id')!;

    final manager = $$JourneysTableTableManager(
      $_db,
      $_db.journeys,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_journeyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StopEventsTableFilterComposer
    extends Composer<_$AppDatabase, $StopEventsTable> {
  $$StopEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromState => $composableBuilder(
    column: $table.fromState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toState => $composableBuilder(
    column: $table.toState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$JourneysTableFilterComposer get journeyId {
    final $$JourneysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableFilterComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StopEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $StopEventsTable> {
  $$StopEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stopId => $composableBuilder(
    column: $table.stopId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromState => $composableBuilder(
    column: $table.fromState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toState => $composableBuilder(
    column: $table.toState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trigger => $composableBuilder(
    column: $table.trigger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$JourneysTableOrderingComposer get journeyId {
    final $$JourneysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableOrderingComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StopEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StopEventsTable> {
  $$StopEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get stopId =>
      $composableBuilder(column: $table.stopId, builder: (column) => column);

  GeneratedColumn<String> get fromState =>
      $composableBuilder(column: $table.fromState, builder: (column) => column);

  GeneratedColumn<String> get toState =>
      $composableBuilder(column: $table.toState, builder: (column) => column);

  GeneratedColumn<String> get trigger =>
      $composableBuilder(column: $table.trigger, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$JourneysTableAnnotationComposer get journeyId {
    final $$JourneysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableAnnotationComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StopEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StopEventsTable,
          StopEventRow,
          $$StopEventsTableFilterComposer,
          $$StopEventsTableOrderingComposer,
          $$StopEventsTableAnnotationComposer,
          $$StopEventsTableCreateCompanionBuilder,
          $$StopEventsTableUpdateCompanionBuilder,
          (StopEventRow, $$StopEventsTableReferences),
          StopEventRow,
          PrefetchHooks Function({bool journeyId})
        > {
  $$StopEventsTableTableManager(_$AppDatabase db, $StopEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StopEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StopEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StopEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> journeyId = const Value.absent(),
                Value<String> stopId = const Value.absent(),
                Value<String> fromState = const Value.absent(),
                Value<String> toState = const Value.absent(),
                Value<String> trigger = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StopEventsCompanion(
                id: id,
                journeyId: journeyId,
                stopId: stopId,
                fromState: fromState,
                toState: toState,
                trigger: trigger,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String journeyId,
                required String stopId,
                required String fromState,
                required String toState,
                required String trigger,
                required DateTime createdAt,
              }) => StopEventsCompanion.insert(
                id: id,
                journeyId: journeyId,
                stopId: stopId,
                fromState: fromState,
                toState: toState,
                trigger: trigger,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StopEventsTable, StopEventRow>(table),
                  $$StopEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({journeyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (journeyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.journeyId,
                        referencedTable: $$StopEventsTableReferences
                            ._journeyIdTable(db),
                        referencedColumn: $$StopEventsTableReferences
                            ._journeyIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$StopEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StopEventsTable,
      StopEventRow,
      $$StopEventsTableFilterComposer,
      $$StopEventsTableOrderingComposer,
      $$StopEventsTableAnnotationComposer,
      $$StopEventsTableCreateCompanionBuilder,
      $$StopEventsTableUpdateCompanionBuilder,
      (StopEventRow, $$StopEventsTableReferences),
      StopEventRow,
      PrefetchHooks Function({bool journeyId})
    >;
typedef $$PositionLogTableCreateCompanionBuilder =
    PositionLogCompanion Function({
      Value<int> id,
      required String journeyId,
      required double latitude,
      required double longitude,
      required double accuracyM,
      Value<double?> speedMps,
      Value<double?> bearingDeg,
      Value<double?> chainageM,
      Value<double?> crossTrackM,
      required DateTime recordedAt,
      required bool accepted,
    });
typedef $$PositionLogTableUpdateCompanionBuilder =
    PositionLogCompanion Function({
      Value<int> id,
      Value<String> journeyId,
      Value<double> latitude,
      Value<double> longitude,
      Value<double> accuracyM,
      Value<double?> speedMps,
      Value<double?> bearingDeg,
      Value<double?> chainageM,
      Value<double?> crossTrackM,
      Value<DateTime> recordedAt,
      Value<bool> accepted,
    });

final class $$PositionLogTableReferences
    extends BaseReferences<_$AppDatabase, $PositionLogTable, PositionLogRow> {
  $$PositionLogTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $JourneysTable _journeyIdTable(_$AppDatabase db) =>
      db.journeys.createAlias('position_log__journey_id__journeys__id');

  $$JourneysTableProcessedTableManager get journeyId {
    final $_column = $_itemColumn<String>('journey_id')!;

    final manager = $$JourneysTableTableManager(
      $_db,
      $_db.journeys,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_journeyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PositionLogTableFilterComposer
    extends Composer<_$AppDatabase, $PositionLogTable> {
  $$PositionLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bearingDeg => $composableBuilder(
    column: $table.bearingDeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chainageM => $composableBuilder(
    column: $table.chainageM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get crossTrackM => $composableBuilder(
    column: $table.crossTrackM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get accepted => $composableBuilder(
    column: $table.accepted,
    builder: (column) => ColumnFilters(column),
  );

  $$JourneysTableFilterComposer get journeyId {
    final $$JourneysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableFilterComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionLogTableOrderingComposer
    extends Composer<_$AppDatabase, $PositionLogTable> {
  $$PositionLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyM => $composableBuilder(
    column: $table.accuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bearingDeg => $composableBuilder(
    column: $table.bearingDeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chainageM => $composableBuilder(
    column: $table.chainageM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get crossTrackM => $composableBuilder(
    column: $table.crossTrackM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get accepted => $composableBuilder(
    column: $table.accepted,
    builder: (column) => ColumnOrderings(column),
  );

  $$JourneysTableOrderingComposer get journeyId {
    final $$JourneysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableOrderingComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $PositionLogTable> {
  $$PositionLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyM =>
      $composableBuilder(column: $table.accuracyM, builder: (column) => column);

  GeneratedColumn<double> get speedMps =>
      $composableBuilder(column: $table.speedMps, builder: (column) => column);

  GeneratedColumn<double> get bearingDeg => $composableBuilder(
    column: $table.bearingDeg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get chainageM =>
      $composableBuilder(column: $table.chainageM, builder: (column) => column);

  GeneratedColumn<double> get crossTrackM => $composableBuilder(
    column: $table.crossTrackM,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get accepted =>
      $composableBuilder(column: $table.accepted, builder: (column) => column);

  $$JourneysTableAnnotationComposer get journeyId {
    final $$JourneysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.journeyId,
      referencedTable: $db.journeys,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$JourneysTableAnnotationComposer(
            $db: $db,
            $table: $db.journeys,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PositionLogTable,
          PositionLogRow,
          $$PositionLogTableFilterComposer,
          $$PositionLogTableOrderingComposer,
          $$PositionLogTableAnnotationComposer,
          $$PositionLogTableCreateCompanionBuilder,
          $$PositionLogTableUpdateCompanionBuilder,
          (PositionLogRow, $$PositionLogTableReferences),
          PositionLogRow,
          PrefetchHooks Function({bool journeyId})
        > {
  $$PositionLogTableTableManager(_$AppDatabase db, $PositionLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PositionLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PositionLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PositionLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> journeyId = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double> accuracyM = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<double?> bearingDeg = const Value.absent(),
                Value<double?> chainageM = const Value.absent(),
                Value<double?> crossTrackM = const Value.absent(),
                Value<DateTime> recordedAt = const Value.absent(),
                Value<bool> accepted = const Value.absent(),
              }) => PositionLogCompanion(
                id: id,
                journeyId: journeyId,
                latitude: latitude,
                longitude: longitude,
                accuracyM: accuracyM,
                speedMps: speedMps,
                bearingDeg: bearingDeg,
                chainageM: chainageM,
                crossTrackM: crossTrackM,
                recordedAt: recordedAt,
                accepted: accepted,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String journeyId,
                required double latitude,
                required double longitude,
                required double accuracyM,
                Value<double?> speedMps = const Value.absent(),
                Value<double?> bearingDeg = const Value.absent(),
                Value<double?> chainageM = const Value.absent(),
                Value<double?> crossTrackM = const Value.absent(),
                required DateTime recordedAt,
                required bool accepted,
              }) => PositionLogCompanion.insert(
                id: id,
                journeyId: journeyId,
                latitude: latitude,
                longitude: longitude,
                accuracyM: accuracyM,
                speedMps: speedMps,
                bearingDeg: bearingDeg,
                chainageM: chainageM,
                crossTrackM: crossTrackM,
                recordedAt: recordedAt,
                accepted: accepted,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PositionLogTable, PositionLogRow>(table),
                  $$PositionLogTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({journeyId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (journeyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.journeyId,
                        referencedTable: $$PositionLogTableReferences
                            ._journeyIdTable(db),
                        referencedColumn: $$PositionLogTableReferences
                            ._journeyIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PositionLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PositionLogTable,
      PositionLogRow,
      $$PositionLogTableFilterComposer,
      $$PositionLogTableOrderingComposer,
      $$PositionLogTableAnnotationComposer,
      $$PositionLogTableCreateCompanionBuilder,
      $$PositionLogTableUpdateCompanionBuilder,
      (PositionLogRow, $$PositionLogTableReferences),
      PositionLogRow,
      PrefetchHooks Function({bool journeyId})
    >;
typedef $$OfflineRegionsTableCreateCompanionBuilder =
    OfflineRegionsCompanion Function({
      required String id,
      required String routeId,
      required String packageVersion,
      Value<int?> maplibreRegionId,
      required String status,
      Value<int> completedResources,
      Value<int> requiredResources,
      Value<int> bytes,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$OfflineRegionsTableUpdateCompanionBuilder =
    OfflineRegionsCompanion Function({
      Value<String> id,
      Value<String> routeId,
      Value<String> packageVersion,
      Value<int?> maplibreRegionId,
      Value<String> status,
      Value<int> completedResources,
      Value<int> requiredResources,
      Value<int> bytes,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$OfflineRegionsTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineRegionsTable> {
  $$OfflineRegionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageVersion => $composableBuilder(
    column: $table.packageVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maplibreRegionId => $composableBuilder(
    column: $table.maplibreRegionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedResources => $composableBuilder(
    column: $table.completedResources,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get requiredResources => $composableBuilder(
    column: $table.requiredResources,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OfflineRegionsTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineRegionsTable> {
  $$OfflineRegionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageVersion => $composableBuilder(
    column: $table.packageVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maplibreRegionId => $composableBuilder(
    column: $table.maplibreRegionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedResources => $composableBuilder(
    column: $table.completedResources,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get requiredResources => $composableBuilder(
    column: $table.requiredResources,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineRegionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineRegionsTable> {
  $$OfflineRegionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get packageVersion => $composableBuilder(
    column: $table.packageVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maplibreRegionId => $composableBuilder(
    column: $table.maplibreRegionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get completedResources => $composableBuilder(
    column: $table.completedResources,
    builder: (column) => column,
  );

  GeneratedColumn<int> get requiredResources => $composableBuilder(
    column: $table.requiredResources,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OfflineRegionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineRegionsTable,
          OfflineRegionRow,
          $$OfflineRegionsTableFilterComposer,
          $$OfflineRegionsTableOrderingComposer,
          $$OfflineRegionsTableAnnotationComposer,
          $$OfflineRegionsTableCreateCompanionBuilder,
          $$OfflineRegionsTableUpdateCompanionBuilder,
          (
            OfflineRegionRow,
            BaseReferences<
              _$AppDatabase,
              $OfflineRegionsTable,
              OfflineRegionRow
            >,
          ),
          OfflineRegionRow,
          PrefetchHooks Function()
        > {
  $$OfflineRegionsTableTableManager(
    _$AppDatabase db,
    $OfflineRegionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineRegionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OfflineRegionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OfflineRegionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> routeId = const Value.absent(),
                Value<String> packageVersion = const Value.absent(),
                Value<int?> maplibreRegionId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> completedResources = const Value.absent(),
                Value<int> requiredResources = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OfflineRegionsCompanion(
                id: id,
                routeId: routeId,
                packageVersion: packageVersion,
                maplibreRegionId: maplibreRegionId,
                status: status,
                completedResources: completedResources,
                requiredResources: requiredResources,
                bytes: bytes,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String routeId,
                required String packageVersion,
                Value<int?> maplibreRegionId = const Value.absent(),
                required String status,
                Value<int> completedResources = const Value.absent(),
                Value<int> requiredResources = const Value.absent(),
                Value<int> bytes = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OfflineRegionsCompanion.insert(
                id: id,
                routeId: routeId,
                packageVersion: packageVersion,
                maplibreRegionId: maplibreRegionId,
                status: status,
                completedResources: completedResources,
                requiredResources: requiredResources,
                bytes: bytes,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OfflineRegionsTable, OfflineRegionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OfflineRegionsTable,
                    OfflineRegionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OfflineRegionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineRegionsTable,
      OfflineRegionRow,
      $$OfflineRegionsTableFilterComposer,
      $$OfflineRegionsTableOrderingComposer,
      $$OfflineRegionsTableAnnotationComposer,
      $$OfflineRegionsTableCreateCompanionBuilder,
      $$OfflineRegionsTableUpdateCompanionBuilder,
      (
        OfflineRegionRow,
        BaseReferences<_$AppDatabase, $OfflineRegionsTable, OfflineRegionRow>,
      ),
      OfflineRegionRow,
      PrefetchHooks Function()
    >;
typedef $$CustomRoutesTableCreateCompanionBuilder =
    CustomRoutesCompanion Function({
      required String routeId,
      required String name,
      required String draftJson,
      required String geometryGeoJson,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CustomRoutesTableUpdateCompanionBuilder =
    CustomRoutesCompanion Function({
      Value<String> routeId,
      Value<String> name,
      Value<String> draftJson,
      Value<String> geometryGeoJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CustomRoutesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomRoutesTable> {
  $$CustomRoutesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get draftJson => $composableBuilder(
    column: $table.draftJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get geometryGeoJson => $composableBuilder(
    column: $table.geometryGeoJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomRoutesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomRoutesTable> {
  $$CustomRoutesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get routeId => $composableBuilder(
    column: $table.routeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get draftJson => $composableBuilder(
    column: $table.draftJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get geometryGeoJson => $composableBuilder(
    column: $table.geometryGeoJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomRoutesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomRoutesTable> {
  $$CustomRoutesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get draftJson =>
      $composableBuilder(column: $table.draftJson, builder: (column) => column);

  GeneratedColumn<String> get geometryGeoJson => $composableBuilder(
    column: $table.geometryGeoJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CustomRoutesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomRoutesTable,
          CustomRouteRow,
          $$CustomRoutesTableFilterComposer,
          $$CustomRoutesTableOrderingComposer,
          $$CustomRoutesTableAnnotationComposer,
          $$CustomRoutesTableCreateCompanionBuilder,
          $$CustomRoutesTableUpdateCompanionBuilder,
          (
            CustomRouteRow,
            BaseReferences<_$AppDatabase, $CustomRoutesTable, CustomRouteRow>,
          ),
          CustomRouteRow,
          PrefetchHooks Function()
        > {
  $$CustomRoutesTableTableManager(_$AppDatabase db, $CustomRoutesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomRoutesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomRoutesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomRoutesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> routeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> draftJson = const Value.absent(),
                Value<String> geometryGeoJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomRoutesCompanion(
                routeId: routeId,
                name: name,
                draftJson: draftJson,
                geometryGeoJson: geometryGeoJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String routeId,
                required String name,
                required String draftJson,
                required String geometryGeoJson,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomRoutesCompanion.insert(
                routeId: routeId,
                name: name,
                draftJson: draftJson,
                geometryGeoJson: geometryGeoJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomRoutesTable, CustomRouteRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CustomRoutesTable,
                    CustomRouteRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomRoutesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomRoutesTable,
      CustomRouteRow,
      $$CustomRoutesTableFilterComposer,
      $$CustomRoutesTableOrderingComposer,
      $$CustomRoutesTableAnnotationComposer,
      $$CustomRoutesTableCreateCompanionBuilder,
      $$CustomRoutesTableUpdateCompanionBuilder,
      (
        CustomRouteRow,
        BaseReferences<_$AppDatabase, $CustomRoutesTable, CustomRouteRow>,
      ),
      CustomRouteRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$JourneysTableTableManager get journeys =>
      $$JourneysTableTableManager(_db, _db.journeys);
  $$JourneyStopsTableTableManager get journeyStops =>
      $$JourneyStopsTableTableManager(_db, _db.journeyStops);
  $$NotificationEventsTableTableManager get notificationEvents =>
      $$NotificationEventsTableTableManager(_db, _db.notificationEvents);
  $$StopEventsTableTableManager get stopEvents =>
      $$StopEventsTableTableManager(_db, _db.stopEvents);
  $$PositionLogTableTableManager get positionLog =>
      $$PositionLogTableTableManager(_db, _db.positionLog);
  $$OfflineRegionsTableTableManager get offlineRegions =>
      $$OfflineRegionsTableTableManager(_db, _db.offlineRegions);
  $$CustomRoutesTableTableManager get customRoutes =>
      $$CustomRoutesTableTableManager(_db, _db.customRoutes);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
