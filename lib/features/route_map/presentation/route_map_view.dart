import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/map/map_config.dart';
import '../../../core/navigation_engine/geo_point.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../../route_stops/domain/route_stop.dart';
import '../domain/route_map_data.dart';

/// Draws a route's line, endpoints and stops on a MapLibre map.
///
/// Rendering only: what to draw comes from [RouteMapData]; no business logic
/// lives here.
class RouteMapView extends StatefulWidget {
  const RouteMapView({
    super.key,
    required this.bundle,
    this.interactive = true,
    this.fitPadding = 48,
    this.onMapReady,
    this.driverPosition,
    this.followDriver = false,
  });

  final RouteBundle bundle;

  /// Driver puck position, or null to hide it.
  final GeoPoint? driverPosition;

  /// Keeps the camera centred on [driverPosition].
  final bool followDriver;

  /// Preview maps disable gestures so they scroll with the page.
  final bool interactive;
  final double fitPadding;

  /// Called once the style and route overlays are loaded. Later phases use
  /// this to add the driver's position.
  final void Function(MapLibreMapController controller)? onMapReady;

  @override
  State<RouteMapView> createState() => _RouteMapViewState();
}

class _RouteMapViewState extends State<RouteMapView> {
  static const _routeSource = 'route-line';
  static const _endpointSource = 'route-endpoints';
  static const _stopSource = 'route-stops';
  static const _driverSource = 'driver';

  MapLibreMapController? _controller;
  late RouteMapData _data = RouteMapData.fromBundle(widget.bundle);
  bool _styleReady = false;

  @override
  void didUpdateWidget(RouteMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bundle, widget.bundle)) {
      _data = RouteMapData.fromBundle(widget.bundle);
      if (_styleReady) _refreshSources();
    }
    if (_styleReady && oldWidget.driverPosition != widget.driverPosition) {
      _updateDriver();
    }
  }

  Map<String, dynamic> get _driverGeoJson {
    final p = widget.driverPosition;
    return {
      'type': 'FeatureCollection',
      'features': [
        if (p != null)
          {
            'type': 'Feature',
            'properties': <String, dynamic>{},
            'geometry': {
              'type': 'Point',
              'coordinates': [p.longitude, p.latitude],
            },
          },
      ],
    };
  }

  Future<void> _updateDriver() async {
    final c = _controller;
    if (c == null) return;
    await c.setGeoJsonSource(_driverSource, _driverGeoJson);
    final p = widget.driverPosition;
    if (widget.followDriver && p != null) {
      await c.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(p.latitude, p.longitude), 16),
        duration: const Duration(milliseconds: 600),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = _data.cameraBounds;
    return MapLibreMap(
      styleString: MapConfig.styleUrl,
      initialCameraPosition: CameraPosition(
        target: LatLng(
          (b.southWest.latitude + b.northEast.latitude) / 2,
          (b.southWest.longitude + b.northEast.longitude) / 2,
        ),
        zoom: _data.bounds == null ? 3.5 : 9,
      ),
      onMapCreated: (c) => _controller = c,
      onStyleLoadedCallback: _onStyleLoaded,
      compassEnabled: widget.interactive,
      rotateGesturesEnabled: widget.interactive,
      scrollGesturesEnabled: widget.interactive,
      zoomGesturesEnabled: widget.interactive,
      tiltGesturesEnabled: false,
      doubleClickZoomEnabled: widget.interactive,
      attributionEnabled: true,
      myLocationEnabled: false,
    );
  }

  Future<void> _onStyleLoaded() async {
    final c = _controller;
    if (c == null) return;
    await c.addGeoJsonSource(_routeSource, _data.routeLine);
    await c.addGeoJsonSource(_endpointSource, _data.endpoints);
    await c.addGeoJsonSource(_stopSource, _data.stops);

    await c.addLineLayer(
      _routeSource,
      'route-casing',
      const LineLayerProperties(
        lineColor: MapConfig.routeCasingColor,
        lineWidth: 9,
        lineJoin: 'round',
        lineCap: 'round',
      ),
      enableInteraction: false,
    );
    await c.addLineLayer(
      _routeSource,
      'route-line',
      const LineLayerProperties(
        lineColor: MapConfig.routeColor,
        lineWidth: 5,
        lineJoin: 'round',
        lineCap: 'round',
      ),
      enableInteraction: false,
    );
    await c.addCircleLayer(
      _endpointSource,
      'route-endpoints',
      const CircleLayerProperties(
        circleRadius: 8,
        circleColor: [
          'match',
          ['get', 'kind'],
          'origin',
          MapConfig.originColor,
          MapConfig.destinationColor,
        ],
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ),
      enableInteraction: false,
    );
    await c.addCircleLayer(
      _stopSource,
      'route-stops',
      CircleLayerProperties(
        circleRadius: 9,
        circleColor: [
          'match',
          ['get', 'category'],
          for (final e in RouteMapData.categoryColors.entries) ...[
            e.key.jsonValue,
            e.value,
          ],
          '#455A64',
        ],
        // Unverified or off-corridor stops are drawn faded.
        circleOpacity: [
          'case',
          [
            'all',
            ['get', 'verified'],
            ['get', 'on_corridor'],
          ],
          1.0,
          0.45,
        ],
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 2.5,
      ),
      enableInteraction: false,
    );
    await c.addSymbolLayer(
      _stopSource,
      'route-stop-labels',
      const SymbolLayerProperties(
        textField: ['get', 'label'],
        textFont: MapConfig.labelFont,
        textSize: 12,
        textOffset: [0, 1.4],
        textAnchor: 'top',
        textHaloColor: '#FFFFFF',
        textHaloWidth: 1.5,
        textOptional: true,
      ),
      minzoom: 11,
      enableInteraction: false,
    );

    await c.addGeoJsonSource(_driverSource, _driverGeoJson);
    await c.addCircleLayer(
      _driverSource,
      'driver-puck',
      const CircleLayerProperties(
        circleRadius: 10,
        circleColor: MapConfig.driverColor,
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ),
      enableInteraction: false,
    );

    _styleReady = true;
    if (widget.followDriver && widget.driverPosition != null) {
      await _updateDriver();
    } else {
      await _fitCamera();
    }
    widget.onMapReady?.call(c);
  }

  Future<void> _refreshSources() async {
    final c = _controller;
    if (c == null) return;
    await c.setGeoJsonSource(_routeSource, _data.routeLine);
    await c.setGeoJsonSource(_endpointSource, _data.endpoints);
    await c.setGeoJsonSource(_stopSource, _data.stops);
    await _fitCamera();
  }

  Future<void> _fitCamera() async {
    final c = _controller;
    final bounds = _data.bounds;
    if (c == null || bounds == null) return;
    final p = widget.fitPadding;
    await c.moveCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            bounds.southWest.latitude,
            bounds.southWest.longitude,
          ),
          northeast: LatLng(
            bounds.northEast.latitude,
            bounds.northEast.longitude,
          ),
        ),
        left: p,
        top: p,
        right: p,
        bottom: p,
      ),
    );
  }
}

/// Category colour for use in widgets (legend, lists).
Color stopCategoryColor(StopCategory category) {
  final hex = RouteMapData.categoryColors[category]!.substring(1);
  return Color(int.parse('FF$hex', radix: 16));
}
