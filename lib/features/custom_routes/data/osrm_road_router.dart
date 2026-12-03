import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../../core/map/map_config.dart';
import '../../../core/navigation_engine/geo_point.dart';
import '../domain/road_router.dart';

/// Driving routes from an OSRM server (free, open source, no API key).
///
/// [MapConfig.routingUrl] points at the public OSRM demo server, which is
/// meant for light use; point it at your own OSRM server for a large fleet.
class OsrmRoadRouter implements RoadRouter {
  OsrmRoadRouter({
    this.baseUrl = MapConfig.routingUrl,
    this.timeout = const Duration(seconds: 20),
    HttpClient Function()? clientFactory,
  }) : _clientFactory = clientFactory ?? HttpClient.new;

  final String baseUrl;
  final Duration timeout;
  final HttpClient Function() _clientFactory;

  @override
  Future<RoadRoute> route(List<GeoPoint> waypoints) async {
    if (waypoints.length < 2) {
      throw const RoadRouteException('Pick a start and a destination.');
    }
    final coords = waypoints
        .map(
          (p) =>
              '${p.longitude.toStringAsFixed(6)},${p.latitude.toStringAsFixed(6)}',
        )
        .join(';');
    final uri = Uri.parse(
      '$baseUrl/route/v1/driving/$coords'
      '?overview=full&geometries=geojson&steps=false&alternatives=false',
    );
    final client = _clientFactory()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(uri).timeout(timeout);
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'DriverNavigationApp/1.0 (com.axentrasoft.driver_navigation_app)',
      );
      final response = await request.close().timeout(timeout);
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(timeout);
      return parseResponse(response.statusCode, body);
    } on SocketException {
      throw const RoadRouteException(
        'No internet. Connect to the internet to calculate the road route; '
        'journeys on the saved route work offline.',
      );
    } on TimeoutException {
      throw const RoadRouteException(
        'The route server did not answer in time. Try again.',
      );
    } on HttpException {
      throw const RoadRouteException('Could not reach the route server.');
    } finally {
      client.close(force: true);
    }
  }

  /// Parses an OSRM `/route` response. Public for tests.
  static RoadRoute parseResponse(int status, String body) {
    Map<String, dynamic> json;
    try {
      json = jsonDecode(body) as Map<String, dynamic>;
    } on Object {
      throw RoadRouteException('Route server error ($status).');
    }
    final code = json['code'];
    if (code == 'NoRoute') {
      throw const RoadRouteException(
        'No road connects these points. Move them onto roads.',
      );
    }
    if (code == 'NoSegment') {
      throw const RoadRouteException(
        'A point is too far from any road. Move it onto a road.',
      );
    }
    if (status != 200 || code != 'Ok') {
      throw RoadRouteException(
        'Route server error: ${json['message'] ?? code ?? status}.',
      );
    }
    final routes = json['routes'];
    if (routes is! List || routes.isEmpty) {
      throw const RoadRouteException('No road route found.');
    }
    final r = routes.first as Map<String, dynamic>;
    final coords = (r['geometry'] as Map<String, dynamic>)['coordinates'];
    final points = <GeoPoint>[
      for (final c in coords as List)
        GeoPoint(((c as List)[1] as num).toDouble(), (c[0] as num).toDouble()),
    ];
    if (points.length < 2) {
      throw const RoadRouteException('The road route is empty.');
    }
    return RoadRoute(
      points: points,
      distanceMeters: (r['distance'] as num).toDouble(),
      durationSeconds: (r['duration'] as num).toDouble(),
    );
  }
}
