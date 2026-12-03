import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/map/map_config.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../../route_stops/domain/route_stop.dart';
import '../domain/driver_marker.dart';
import '../domain/route_map_data.dart';

/// Draws a route's line, endpoints and stops on a MapLibre map, plus the
/// driver's puck, GPS accuracy ring and the part of the route already driven.
///
/// Rendering only: what to draw comes from [RouteMapData] and
/// [DriverMarker]; no business logic lives here.
class RouteMapView extends StatefulWidget {
  const RouteMapView({
    super.key,
    required this.bundle,
    this.interactive = true,
    this.fitPadding = 48,
    this.fitTopInset = 0,
    this.onMapReady,
    this.driver,
    this.travelledMeters,
    this.followDriver = false,
    this.rotateWithHeading = false,
    this.showCameraControls,
    this.controlsPadding = const EdgeInsets.all(12),
  });

  final RouteBundle bundle;

  /// Driver puck, or null to hide it.
  final DriverMarker? driver;

  /// Metres of the route already driven; drawn faded. Null draws none.
  final double? travelledMeters;

  /// Starts with the camera following [driver]. Panning the map stops
  /// following until the recenter button is pressed.
  final bool followDriver;

  /// While following, turns the map so the direction of travel points up.
  final bool rotateWithHeading;

  /// Recenter and overview buttons; defaults to [interactive].
  final bool? showCameraControls;
  final EdgeInsets controlsPadding;

  /// Preview maps disable gestures so they scroll with the page.
  final bool interactive;
  final double fitPadding;

  /// Extra room at the top when fitting, for a card drawn over the map.
  final double fitTopInset;

  /// Called once the style and route overlays are loaded.
  final void Function(MapLibreMapController controller)? onMapReady;

  @override
  State<RouteMapView> createState() => _RouteMapViewState();
}

class _RouteMapViewState extends State<RouteMapView> {
  static const _routeSource = 'route-line';
  static const _travelledSource = 'route-travelled';
  static const _endpointSource = 'route-endpoints';
  static const _stopSource = 'route-stops';
  static const _driverSource = 'driver';

  /// Beyond this distance from the route, following frames the driver and
  /// the route together instead of zooming in on the driver.
  static const _farFromRouteMeters = 500.0;

  MapLibreMapController? _controller;
  late RouteMapData _data = RouteMapData.fromBundle(widget.bundle);
  bool _styleReady = false;
  late bool _following = widget.followDriver;
  double _bearing = 0;
  double? _zoom;

  /// Set once the driver pans or zooms; the camera is then theirs until a
  /// button is pressed.
  bool _userMoved = false;
  Size? _lastSize;

  @override
  void didUpdateWidget(RouteMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bundle, widget.bundle)) {
      _data = RouteMapData.fromBundle(widget.bundle);
      if (_styleReady) _refreshSources();
    }
    if (!_styleReady) return;
    if (oldWidget.driver != widget.driver) {
      _updateDriver(firstSeen: oldWidget.driver == null);
    }
    if (oldWidget.travelledMeters != widget.travelledMeters) {
      _controller?.setGeoJsonSource(_travelledSource, _travelledGeoJson);
    }
  }

  Map<String, dynamic> get _driverGeoJson =>
      widget.driver?.toGeoJson() ?? DriverMarker.emptyGeoJson;

  Map<String, dynamic> get _travelledGeoJson => RouteMapData.travelledLine(
    widget.bundle.polyline,
    widget.travelledMeters,
  );

  Future<void> _updateDriver({bool firstSeen = false}) async {
    final c = _controller;
    if (c == null) return;
    await c.setGeoJsonSource(_driverSource, _driverGeoJson);
    if (_following) {
      await _moveToDriver();
    } else if (firstSeen) {
      // Bring the driver into the overview the first time they appear.
      await _reframe();
    }
  }

  Future<void> _moveToDriver() async {
    final c = _controller;
    final d = widget.driver;
    if (c == null || d == null) return;
    // Far from the route (at home, before driving to the start): a street-
    // level view would show no route at all, so frame both instead.
    final route = widget.bundle.polyline;
    if (route != null &&
        route.project(d.point).crossTrackMeters > _farFromRouteMeters) {
      _bearing = 0;
      await _fitCamera(includeDriver: true);
      return;
    }
    if (widget.rotateWithHeading && d.headingDegrees != null) {
      _bearing = d.headingDegrees!;
    }
    await c.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(d.point.latitude, d.point.longitude),
          zoom: _zoom ?? MapConfig.followZoom,
          bearing: _bearing,
        ),
      ),
      duration: const Duration(milliseconds: 600),
    );
  }

  void _onCameraMoveStarted(CameraMoveReason reason) {
    if (reason != CameraMoveReason.gesture || !mounted) return;
    _userMoved = true;
    if (_following) setState(() => _following = false);
  }

  void _onCameraIdle() {
    final z = _controller?.cameraPosition?.zoom;
    // Keep the driver's own zoom while following; a fit-to-route zoom is
    // too far out to follow with.
    if (_following && z != null && z >= 12) _zoom = z;
  }

  Future<void> _recenter() async {
    _userMoved = false;
    setState(() => _following = true);
    _zoom ??= MapConfig.followZoom;
    await _moveToDriver();
  }

  Future<void> _overview() async {
    _userMoved = false;
    setState(() => _following = false);
    _bearing = 0;
    await _fitCamera(includeDriver: true);
  }

  @override
  Widget build(BuildContext context) {
    final b = _data.cameraBounds;
    final map = MapLibreMap(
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
      onCameraMoveStarted: _onCameraMoveStarted,
      onCameraIdle: _onCameraIdle,
      compassEnabled: widget.interactive,
      rotateGesturesEnabled: widget.interactive,
      scrollGesturesEnabled: widget.interactive,
      zoomGesturesEnabled: widget.interactive,
      tiltGesturesEnabled: false,
      doubleClickZoomEnabled: widget.interactive,
      attributionEnabled: true,
      myLocationEnabled: false,
    );
    // The map's height changes as banners above it come and go; refit then
    // so the route (or the driver) stays framed instead of drifting off.
    final sized = LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (_lastSize != null && _lastSize != size) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _reframe());
        }
        _lastSize = size;
        return map;
      },
    );
    if (!(widget.showCameraControls ?? widget.interactive)) return sized;
    return Stack(
      children: [
        Positioned.fill(child: sized),
        Positioned(
          right: widget.controlsPadding.right,
          bottom: widget.controlsPadding.bottom,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.small(
                heroTag: null,
                tooltip: 'Show whole route',
                onPressed: _styleReady ? _overview : null,
                child: const Icon(Icons.route),
              ),
              if (widget.driver != null && !_following) ...[
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: null,
                  tooltip: 'Centre on my location',
                  onPressed: _styleReady ? _recenter : null,
                  child: const Icon(Icons.my_location),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _onStyleLoaded() async {
    final c = _controller;
    if (c == null) return;
    await _addDriverImages(c);
    await c.addGeoJsonSource(_routeSource, _data.routeLine);
    await c.addGeoJsonSource(_travelledSource, _travelledGeoJson);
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
    await c.addLineLayer(
      _travelledSource,
      'route-travelled',
      const LineLayerProperties(
        lineColor: MapConfig.travelledColor,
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
    // GPS accuracy ring, in metres on the ground at every zoom.
    await c.addCircleLayer(
      _driverSource,
      'driver-accuracy',
      const CircleLayerProperties(
        circleRadius: [
          'interpolate',
          ['exponential', 2],
          ['zoom'],
          0,
          0,
          22,
          ['get', 'accuracy_px22'],
        ],
        circleColor: MapConfig.driverColor,
        circleOpacity: 0.12,
        circleStrokeColor: MapConfig.driverColor,
        circleStrokeOpacity: 0.35,
        circleStrokeWidth: 1,
        circlePitchAlignment: 'map',
      ),
      filter: [
        '==',
        ['get', 'role'],
        'puck',
      ],
      enableInteraction: false,
    );
    // Raw GPS fix when the puck is snapped onto the route.
    await c.addCircleLayer(
      _driverSource,
      'driver-raw',
      const CircleLayerProperties(
        circleRadius: 5,
        circleColor: MapConfig.rawFixColor,
        circleOpacity: 0.8,
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 1.5,
      ),
      filter: [
        '==',
        ['get', 'role'],
        'raw',
      ],
      enableInteraction: false,
    );
    await c.addSymbolLayer(
      _driverSource,
      'driver-puck',
      const SymbolLayerProperties(
        iconImage: ['get', 'icon'],
        iconRotate: ['get', 'heading'],
        iconRotationAlignment: 'map',
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
        iconOpacity: [
          'match',
          ['get', 'quality'],
          'good',
          1.0,
          0.6,
        ],
      ),
      filter: [
        '==',
        ['get', 'role'],
        'puck',
      ],
      enableInteraction: false,
    );

    if (!mounted) return;
    setState(() => _styleReady = true);
    await _reframe(animate: false);
    widget.onMapReady?.call(c);
  }

  /// Frames the driver when following one, otherwise the route (and the
  /// driver, when known). Leaves the camera alone after a gesture.
  Future<void> _reframe({bool animate = true}) async {
    if (!_styleReady || _userMoved || !mounted) return;
    if (_following && widget.driver != null) {
      await _moveToDriver();
    } else {
      await _fitCamera(includeDriver: true, animate: animate);
    }
  }

  Future<void> _addDriverImages(MapLibreMapController c) async {
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    const teal = Color(0xFF00897B);
    const grey = Color(0xFF9E9E9E);
    for (final (name, arrow, color) in [
      ('driver-arrow', true, teal),
      ('driver-dot', false, teal),
      ('driver-arrow-grey', true, grey),
      ('driver-dot-grey', false, grey),
    ]) {
      final png = await _puckPng(arrow: arrow, color: color, ratio: ratio);
      await c.addImage(name, png, false, ratio);
    }
  }

  Future<void> _refreshSources() async {
    final c = _controller;
    if (c == null) return;
    await c.setGeoJsonSource(_routeSource, _data.routeLine);
    await c.setGeoJsonSource(_travelledSource, _travelledGeoJson);
    await c.setGeoJsonSource(_endpointSource, _data.endpoints);
    await c.setGeoJsonSource(_stopSource, _data.stops);
    await _fitCamera();
  }

  Future<void> _fitCamera({
    bool includeDriver = false,
    bool animate = true,
  }) async {
    final c = _controller;
    final d = widget.driver;
    final bounds = includeDriver && d != null
        ? GeoBounds.around([
            if (_data.bounds case final b?) ...[b.southWest, b.northEast],
            d.point,
          ])
        : _data.bounds;
    if (c == null || bounds == null) return;
    final p = widget.fitPadding;
    final update = CameraUpdate.newLatLngBounds(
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
      top: p + widget.fitTopInset,
      right: p,
      bottom: p,
    );
    if (animate) {
      await c.animateCamera(
        update,
        duration: const Duration(milliseconds: 500),
      );
    } else {
      await c.moveCamera(update);
    }
  }
}

/// Draws the driver puck: a white-ringed disc, with a white arrow pointing
/// up (north) when [arrow] is set; the map rotates it to the heading.
Future<Uint8List> _puckPng({
  required bool arrow,
  required Color color,
  required double ratio,
}) async {
  const logical = 36.0;
  final size = (logical * ratio).ceil();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final c = Offset(size / 2, size / 2);
  final r = size / 2 - 3 * ratio;
  canvas
    ..drawCircle(
      c.translate(0, ratio),
      r,
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 * ratio),
    )
    ..drawCircle(c, r, Paint()..color = const Color(0xFFFFFFFF))
    ..drawCircle(c, r - 3 * ratio, Paint()..color = color);
  if (arrow) {
    final a = r - 3 * ratio;
    final path = Path()
      ..moveTo(c.dx, c.dy - a * 0.65)
      ..lineTo(c.dx + a * 0.48, c.dy + a * 0.5)
      ..lineTo(c.dx, c.dy + a * 0.22)
      ..lineTo(c.dx - a * 0.48, c.dy + a * 0.5)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFFFFF));
  }
  final image = await recorder.endRecording().toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// Category colour for use in widgets (legend, lists).
Color stopCategoryColor(StopCategory category) {
  final hex = RouteMapData.categoryColors[category]!.substring(1);
  return Color(int.parse('FF$hex', radix: 16));
}
