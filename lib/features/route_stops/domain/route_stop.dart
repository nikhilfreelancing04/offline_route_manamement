import '../../../core/navigation_engine/geo_point.dart';

enum StopCategory {
  fuelStation('fuel_station', 'Fuel station'),
  foodSnacks('food_snacks', 'Food / snacks'),
  snacksBreakfast('snacks_breakfast', 'Snacks / breakfast'),
  foodRestArea('food_rest_area', 'Food / rest area');

  const StopCategory(this.jsonValue, this.label);
  final String jsonValue;
  final String label;

  static final Map<String, StopCategory> byJsonValue = {
    for (final c in values) c.jsonValue: c,
  };
}

enum VerificationStatus {
  unverified('unverified'),

  /// Located from a public map (OpenStreetMap), not checked on the ground.
  /// Usable only on routes in test mode.
  mapSourced('map_sourced'),

  /// Placed on the map by the driver on a route they created on the phone.
  /// Usable only on such routes.
  driverPlaced('driver_placed'),
  verified('verified');

  const VerificationStatus(this.jsonValue);
  final String jsonValue;

  static final Map<String, VerificationStatus> byJsonValue = {
    for (final v in values) v.jsonValue: v,
  };
}

/// Side of the road relative to the direction of travel along the route.
enum SideOfRoad {
  left('left'),
  right('right');

  const SideOfRoad(this.jsonValue);
  final String jsonValue;

  static final Map<String, SideOfRoad> byJsonValue = {
    for (final v in values) v.jsonValue: v,
  };
}

/// Where a vehicle actually enters the stop. May differ from the business pin.
class StopAccessPoint {
  const StopAccessPoint({this.location, this.sideOfRoad});
  final GeoPoint? location;
  final SideOfRoad? sideOfRoad;
}

/// A predefined stop, as defined in the static stops JSON.
class RouteStop {
  const RouteStop({
    required this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.accessPoint,
    required this.address,
    required this.description,
    required this.sequence,
    required this.notificationEnabled,
    required this.notificationRadiusMeters,
    required this.arrivalRadiusMeters,
    required this.mandatory,
    required this.instructions,
    required this.verificationStatus,
    required this.verifiedBy,
    required this.verifiedAt,
  });

  final String id;
  final String name;
  final StopCategory category;

  /// Business location. Null until supplied.
  final GeoPoint? location;
  final StopAccessPoint accessPoint;
  final String? address;
  final String? description;

  /// Order along the route. Null until the sequence is confirmed.
  final int? sequence;
  final bool notificationEnabled;
  final double notificationRadiusMeters;
  final double arrivalRadiusMeters;
  final bool mandatory;
  final String? instructions;
  final VerificationStatus verificationStatus;
  final String? verifiedBy;
  final DateTime? verifiedAt;

  bool get hasCoordinates => location != null;
  bool get isVerified => verificationStatus == VerificationStatus.verified;

  /// Point used for route snapping and arrival: the vehicle entrance when
  /// known, otherwise the business location.
  GeoPoint? get navigationPoint => accessPoint.location ?? location;

  /// A stop may take part in a journey (alerts, arrival) only when verified
  /// and located.
  bool get isNavigable => isVerified && navigationPoint != null;
}
