import '../../../core/navigation_engine/geo_point.dart';
import '../../route_stops/domain/route_stop.dart';

/// A point the driver picked on the map, with the name they gave it.
class PickedPlace {
  const PickedPlace({required this.name, required this.point});

  final String name;
  final GeoPoint point;

  PickedPlace copyWith({String? name, GeoPoint? point}) =>
      PickedPlace(name: name ?? this.name, point: point ?? this.point);

  Map<String, dynamic> toJson() => {
    'name': name,
    'latitude': point.latitude,
    'longitude': point.longitude,
  };

  static PickedPlace fromJson(Map<String, dynamic> j) => PickedPlace(
    name: j['name'] as String,
    point: GeoPoint(
      (j['latitude'] as num).toDouble(),
      (j['longitude'] as num).toDouble(),
    ),
  );
}

/// A stop the driver placed on the map for their own route.
class CustomStop {
  const CustomStop({
    required this.id,
    required this.name,
    required this.category,
    required this.point,
    this.mandatory = false,
    this.notificationEnabled = true,
    this.notificationRadiusMeters = defaultNotificationRadius,
    this.arrivalRadiusMeters = defaultArrivalRadius,
    this.instructions,
  });

  static const double defaultNotificationRadius = 1000;
  static const double defaultArrivalRadius = 100;

  final String id;
  final String name;
  final StopCategory category;

  /// Where the vehicle stops: the driver picks this on the map.
  final GeoPoint point;
  final bool mandatory;
  final bool notificationEnabled;
  final double notificationRadiusMeters;
  final double arrivalRadiusMeters;
  final String? instructions;

  CustomStop copyWith({
    String? name,
    StopCategory? category,
    GeoPoint? point,
    bool? mandatory,
    bool? notificationEnabled,
    double? notificationRadiusMeters,
    double? arrivalRadiusMeters,
    String? instructions,
  }) => CustomStop(
    id: id,
    name: name ?? this.name,
    category: category ?? this.category,
    point: point ?? this.point,
    mandatory: mandatory ?? this.mandatory,
    notificationEnabled: notificationEnabled ?? this.notificationEnabled,
    notificationRadiusMeters:
        notificationRadiusMeters ?? this.notificationRadiusMeters,
    arrivalRadiusMeters: arrivalRadiusMeters ?? this.arrivalRadiusMeters,
    instructions: instructions ?? this.instructions,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category.jsonValue,
    'latitude': point.latitude,
    'longitude': point.longitude,
    'mandatory': mandatory,
    'notification_enabled': notificationEnabled,
    'notification_radius_meters': notificationRadiusMeters,
    'arrival_radius_meters': arrivalRadiusMeters,
    'instructions': instructions,
  };

  static CustomStop fromJson(Map<String, dynamic> j) => CustomStop(
    id: j['id'] as String,
    name: j['name'] as String,
    category:
        StopCategory.byJsonValue[j['category']] ?? StopCategory.foodSnacks,
    point: GeoPoint(
      (j['latitude'] as num).toDouble(),
      (j['longitude'] as num).toDouble(),
    ),
    mandatory: j['mandatory'] as bool? ?? false,
    notificationEnabled: j['notification_enabled'] as bool? ?? true,
    notificationRadiusMeters:
        (j['notification_radius_meters'] as num?)?.toDouble() ??
        defaultNotificationRadius,
    arrivalRadiusMeters:
        (j['arrival_radius_meters'] as num?)?.toDouble() ??
        defaultArrivalRadius,
    instructions: j['instructions'] as String?,
  );
}

/// Everything the driver chose for one of their routes. The road line is
/// stored separately (it is calculated from these points).
class CustomRouteDraft {
  const CustomRouteDraft({
    required this.routeId,
    required this.name,
    required this.start,
    required this.destination,
    this.via = const [],
    this.stops = const [],
    this.revision = 1,
  });

  final String routeId;
  final String name;
  final PickedPlace start;
  final PickedPlace destination;

  /// Points the road route must pass through, in order.
  final List<GeoPoint> via;
  final List<CustomStop> stops;

  /// Bumped on every save so a downloaded offline map is known to be stale.
  final int revision;

  /// Waypoints for the road router: start, via points, destination.
  List<GeoPoint> get waypoints => [start.point, ...via, destination.point];

  CustomRouteDraft copyWith({
    String? name,
    PickedPlace? start,
    PickedPlace? destination,
    List<GeoPoint>? via,
    List<CustomStop>? stops,
    int? revision,
  }) => CustomRouteDraft(
    routeId: routeId,
    name: name ?? this.name,
    start: start ?? this.start,
    destination: destination ?? this.destination,
    via: via ?? this.via,
    stops: stops ?? this.stops,
    revision: revision ?? this.revision,
  );

  Map<String, dynamic> toJson() => {
    'route_id': routeId,
    'name': name,
    'revision': revision,
    'start': start.toJson(),
    'destination': destination.toJson(),
    'via': [
      for (final p in via) [p.latitude, p.longitude],
    ],
    'stops': [for (final s in stops) s.toJson()],
  };

  static CustomRouteDraft fromJson(Map<String, dynamic> j) => CustomRouteDraft(
    routeId: j['route_id'] as String,
    name: j['name'] as String,
    revision: (j['revision'] as num?)?.toInt() ?? 1,
    start: PickedPlace.fromJson(j['start'] as Map<String, dynamic>),
    destination: PickedPlace.fromJson(j['destination'] as Map<String, dynamic>),
    via: [
      for (final p in (j['via'] as List? ?? const []))
        GeoPoint(((p as List)[0] as num).toDouble(), (p[1] as num).toDouble()),
    ],
    stops: [
      for (final s in (j['stops'] as List? ?? const []))
        CustomStop.fromJson(s as Map<String, dynamic>),
    ],
  );
}
