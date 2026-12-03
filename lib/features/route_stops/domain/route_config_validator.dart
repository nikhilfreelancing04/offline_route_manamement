import '../../../core/error_handling/config_issue.dart';
import '../../../core/navigation_engine/geo_math.dart';
import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/navigation_engine/route_polyline.dart';
import 'route_bundle.dart';
import 'route_definition.dart';
import 'route_stop.dart';

/// Cross-file and semantic checks that a JSON schema alone cannot express.
class RouteConfigValidator {
  const RouteConfigValidator();

  static const double minNotificationRadius = 200;
  static const double maxNotificationRadius = 5000;
  static const double minArrivalRadius = 20;
  static const double maxArrivalRadius = 500;

  /// Allowed gap between a declared origin/destination and the geometry end.
  static const double endpointToleranceMeters = 200;

  /// Allowed relative difference between declared and computed distance.
  static const double distanceTolerance = 0.02;

  /// Builds a [RouteBundle]. [geometry] is null when the geometry file is
  /// missing or failed to parse (the caller reports why in [priorIssues]).
  RouteBundle build({
    required RouteDefinition route,
    required String routeFile,
    required String stopsFile,
    required String stopsRouteId,
    required String stopsVersion,
    required List<RouteStop> stops,
    required List<GeoPoint>? geometry,
    List<ConfigIssue> priorIssues = const [],
  }) {
    final issues = <ConfigIssue>[...priorIssues];

    if (stopsRouteId != route.routeId) {
      issues.add(
        ConfigIssue.error(
          stopsFile,
          'route_id',
          'is "$stopsRouteId" but the route is "${route.routeId}"',
        ),
      );
    }
    if (route.createdByDriver) {
      // The driver's own route: their choice is the approval.
    } else if (route.testMode) {
      issues.add(
        ConfigIssue.warning(
          routeFile,
          'test_mode',
          'TEST MODE: route and map-sourced stops are not company-approved. '
              'Turn test_mode off before release.',
        ),
      );
    } else if (!route.approved) {
      issues.add(
        ConfigIssue.warning(
          routeFile,
          'approved',
          'route geometry is not yet approved; journeys are blocked',
        ),
      );
    }

    RoutePolyline? polyline;
    if (geometry != null) {
      polyline = _checkGeometry(route, routeFile, geometry, issues);
    }

    _checkStops(
      stops,
      stopsFile,
      issues,
      testMode: route.testMode,
      driverRoute: route.createdByDriver,
    );

    final placements = <String, StopPlacement>{};
    if (polyline != null) {
      for (var i = 0; i < stops.length; i++) {
        final s = stops[i];
        final point = s.navigationPoint;
        if (point == null) continue;
        final proj = polyline.project(point);
        final onCorridor = proj.crossTrackMeters <= route.stopCorridorMeters;
        placements[s.id] = StopPlacement(
          chainageMeters: proj.chainageMeters,
          crossTrackMeters: proj.crossTrackMeters,
          onCorridor: onCorridor,
        );
        if (!onCorridor) {
          issues.add(
            ConfigIssue(
              severity: s.isVerified
                  ? IssueSeverity.error
                  : IssueSeverity.warning,
              file: stopsFile,
              path: 'stops[$i]',
              message:
                  '${s.name} is ${proj.crossTrackMeters.round()} m from the '
                  'route line (stop corridor ${route.stopCorridorMeters.round()} m). '
                  'Check the access point or the route geometry.',
            ),
          );
        }
      }
      _checkSequenceAgainstChainage(stops, placements, stopsFile, issues);
    }

    return RouteBundle(
      definition: route,
      stops: _ordered(stops, placements),
      stopsVersion: stopsVersion,
      polyline: polyline,
      placements: Map.unmodifiable(placements),
      issues: List.unmodifiable(issues),
    );
  }

  RoutePolyline? _checkGeometry(
    RouteDefinition route,
    String routeFile,
    List<GeoPoint> points,
    List<ConfigIssue> issues,
  ) {
    final file = route.geometry.sourceFile;
    final outside = points.indexWhere((p) => !IndiaBounds.contains(p));
    if (outside >= 0) {
      issues.add(
        ConfigIssue.error(
          file,
          'coordinates[$outside]',
          'point is outside India; check longitude/latitude order',
        ),
      );
      return null;
    }
    final polyline = RoutePolyline(points);
    if (polyline.lengthMeters < 100) {
      issues.add(
        ConfigIssue.error(
          file,
          '',
          'route is only ${polyline.lengthMeters.round()} m long',
        ),
      );
      return null;
    }

    void checkEnd(String key, NamedPlace place, GeoPoint end) {
      final loc = place.location;
      if (loc == null) return;
      final d = GeoMath.haversineMeters(loc, end);
      if (d > endpointToleranceMeters) {
        issues.add(
          ConfigIssue.warning(
            routeFile,
            key,
            '${place.name} is ${d.round()} m from the geometry\'s $key point',
          ),
        );
      }
    }

    checkEnd('origin', route.origin, polyline.start);
    checkEnd('destination', route.destination, polyline.end);

    final declared = route.declaredDistanceMeters;
    if (declared != null && declared > 0) {
      final diff = (declared - polyline.lengthMeters).abs() / declared;
      if (diff > distanceTolerance) {
        issues.add(
          ConfigIssue.warning(
            routeFile,
            'distance_meters',
            'declared ${declared.round()} m but geometry measures '
                '${polyline.lengthMeters.round()} m',
          ),
        );
      }
    }
    return polyline;
  }

  void _checkStops(
    List<RouteStop> stops,
    String file,
    List<ConfigIssue> issues, {
    required bool testMode,
    required bool driverRoute,
  }) {
    if (stops.isEmpty) {
      issues.add(ConfigIssue.warning(file, 'stops', 'no stops defined'));
    }
    final ids = <String>{};
    final sequences = <int>{};
    for (var i = 0; i < stops.length; i++) {
      final s = stops[i];
      final path = 'stops[$i]';
      if (s.id.isNotEmpty && !ids.add(s.id)) {
        issues.add(
          ConfigIssue.error(file, '$path.id', 'duplicate id "${s.id}"'),
        );
      }
      final seq = s.sequence;
      if (seq != null) {
        if (seq < 1) {
          issues.add(ConfigIssue.error(file, '$path.sequence', 'must be ≥ 1'));
        } else if (!sequences.add(seq)) {
          issues.add(
            ConfigIssue.error(
              file,
              '$path.sequence',
              'duplicate sequence $seq',
            ),
          );
        }
      }
      if (s.notificationRadiusMeters < minNotificationRadius ||
          s.notificationRadiusMeters > maxNotificationRadius) {
        issues.add(
          ConfigIssue.error(
            file,
            '$path.notification_radius_meters',
            'must be between ${minNotificationRadius.round()} and '
                '${maxNotificationRadius.round()}',
          ),
        );
      }
      if (s.arrivalRadiusMeters < minArrivalRadius ||
          s.arrivalRadiusMeters > maxArrivalRadius) {
        issues.add(
          ConfigIssue.error(
            file,
            '$path.arrival_radius_meters',
            'must be between ${minArrivalRadius.round()} and '
                '${maxArrivalRadius.round()}',
          ),
        );
      }
      if (s.arrivalRadiusMeters >= s.notificationRadiusMeters) {
        issues.add(
          ConfigIssue.error(
            file,
            '$path.arrival_radius_meters',
            'must be smaller than notification_radius_meters',
          ),
        );
      }
      if (s.isVerified) {
        if (!s.hasCoordinates) {
          issues.add(
            ConfigIssue.error(
              file,
              path,
              '${s.name} is marked verified but has no latitude/longitude',
            ),
          );
        }
        if (seq == null) {
          issues.add(
            ConfigIssue.error(
              file,
              '$path.sequence',
              '${s.name} is marked verified but has no sequence',
            ),
          );
        }
      } else if (s.verificationStatus == VerificationStatus.driverPlaced) {
        if (!driverRoute) {
          issues.add(
            ConfigIssue.warning(
              file,
              path,
              '${s.name} was placed by a driver and will not trigger alerts '
              'on a company route',
            ),
          );
        }
      } else if (s.verificationStatus == VerificationStatus.mapSourced) {
        issues.add(
          ConfigIssue.warning(
            file,
            path,
            testMode
                ? '${s.name} uses map data (test mode): alerts are for testing only'
                : '${s.name} uses map data and will not trigger alerts '
                      'outside test mode',
          ),
        );
      } else {
        issues.add(
          ConfigIssue.warning(
            file,
            path,
            '${s.name} is unverified and will not trigger alerts',
          ),
        );
      }
    }
  }

  void _checkSequenceAgainstChainage(
    List<RouteStop> stops,
    Map<String, StopPlacement> placements,
    String file,
    List<ConfigIssue> issues,
  ) {
    final sequenced =
        stops
            .where((s) => s.sequence != null && placements.containsKey(s.id))
            .toList()
          ..sort((a, b) => a.sequence!.compareTo(b.sequence!));
    for (var i = 1; i < sequenced.length; i++) {
      final prev = sequenced[i - 1];
      final cur = sequenced[i];
      if (placements[cur.id]!.chainageMeters <
          placements[prev.id]!.chainageMeters) {
        issues.add(
          ConfigIssue.warning(
            file,
            'stops',
            '${cur.name} (sequence ${cur.sequence}) lies before ${prev.name} '
                '(sequence ${prev.sequence}) along the route',
          ),
        );
      }
    }
  }

  List<RouteStop> _ordered(
    List<RouteStop> stops,
    Map<String, StopPlacement> placements,
  ) {
    final indexed = stops.asMap().entries.toList();
    indexed.sort((a, b) {
      final sa = a.value.sequence, sb = b.value.sequence;
      if (sa != null && sb != null) return sa.compareTo(sb);
      if (sa != null) return -1;
      if (sb != null) return 1;
      final ca = placements[a.value.id]?.chainageMeters;
      final cb = placements[b.value.id]?.chainageMeters;
      if (ca != null && cb != null) return ca.compareTo(cb);
      if (ca != null) return -1;
      if (cb != null) return 1;
      return a.key.compareTo(b.key);
    });
    return List.unmodifiable(indexed.map((e) => e.value));
  }
}
