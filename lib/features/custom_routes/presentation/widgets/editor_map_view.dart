import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/map/map_config.dart';
import '../../../../core/navigation_engine/geo_point.dart';
import '../../../route_map/domain/route_map_data.dart';

enum EditorMarkerKind { start, destination, via, stop, stopOffRoute }

/// A point drawn on the editor map.
class EditorMarker {
  const EditorMarker({required this.point, required this.kind, this.label});
  final GeoPoint point;
  final EditorMarkerKind kind;
  final String? label;

  @override
  bool operator ==(Object other) =>
      other is EditorMarker &&
      other.point == point &&
      other.kind == kind &&
      other.label == label;

  @override
  int get hashCode => Object.hash(point, kind, label);
}

/// Map for picking points: draws a route line and markers, reports taps.
/// Rendering only; the screens decide what a tap means.
class EditorMapView extends StatefulWidget {
  const EditorMapView({
    super.key,
    required this.onTap,
    this.line,
    this.markers = const [],
    this.myLocation,
    this.bottomInset = 0,
  });

  final void Function(GeoPoint point) onTap;
  final List<GeoPoint>? line;
  final List<EditorMarker> markers;

  /// The phone's position, drawn as a small dot and used by the
  /// "my location" button.
  final GeoPoint? myLocation;

  /// Room taken by a panel over the bottom of the map.
  final double bottomInset;

  @override
  State<EditorMapView> createState() => _EditorMapViewState();
}

class _EditorMapViewState extends State<EditorMapView> {
  static const _lineSource = 'editor-line';
  static const _markerSource = 'editor-markers';
  static const _meSource = 'editor-me';

  MapLibreMapController? _controller;
  bool _ready = false;
  bool _framed = false;

  @override
  void didUpdateWidget(EditorMapView old) {
    super.didUpdateWidget(old);
    if (!_ready) return;
    final c = _controller!;
    if (!identical(old.line, widget.line)) {
      c.setGeoJsonSource(_lineSource, _lineGeoJson);
      // Show the whole new road route once it arrives.
      if (widget.line != null) _fit();
    }
    if (!_sameMarkers(old.markers, widget.markers)) {
      c.setGeoJsonSource(_markerSource, _markerGeoJson);
    }
    if (old.myLocation != widget.myLocation) {
      c.setGeoJsonSource(_meSource, _meGeoJson);
      if (!_framed && widget.myLocation != null) _fit();
    }
  }

  static bool _sameMarkers(List<EditorMarker> a, List<EditorMarker> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  Map<String, dynamic> get _lineGeoJson => {
    'type': 'FeatureCollection',
    'features': [
      if (widget.line != null && widget.line!.length >= 2)
        {
          'type': 'Feature',
          'properties': <String, dynamic>{},
          'geometry': {
            'type': 'LineString',
            'coordinates': [
              for (final p in widget.line!) [p.longitude, p.latitude],
            ],
          },
        },
    ],
  };

  Map<String, dynamic> get _markerGeoJson => {
    'type': 'FeatureCollection',
    'features': [
      for (final m in widget.markers)
        {
          'type': 'Feature',
          'properties': {'kind': m.kind.name, 'label': m.label ?? ''},
          'geometry': {
            'type': 'Point',
            'coordinates': [m.point.longitude, m.point.latitude],
          },
        },
    ],
  };

  Map<String, dynamic> get _meGeoJson => {
    'type': 'FeatureCollection',
    'features': [
      if (widget.myLocation != null)
        {
          'type': 'Feature',
          'properties': <String, dynamic>{},
          'geometry': {
            'type': 'Point',
            'coordinates': [
              widget.myLocation!.longitude,
              widget.myLocation!.latitude,
            ],
          },
        },
    ],
  };

  Future<void> _onStyleLoaded() async {
    final c = _controller;
    if (c == null) return;
    await c.addGeoJsonSource(_lineSource, _lineGeoJson);
    await c.addGeoJsonSource(_meSource, _meGeoJson);
    await c.addGeoJsonSource(_markerSource, _markerGeoJson);
    await c.addLineLayer(
      _lineSource,
      'editor-line-casing',
      const LineLayerProperties(
        lineColor: MapConfig.routeCasingColor,
        lineWidth: 9,
        lineJoin: 'round',
        lineCap: 'round',
      ),
      enableInteraction: false,
    );
    await c.addLineLayer(
      _lineSource,
      'editor-line',
      const LineLayerProperties(
        lineColor: MapConfig.routeColor,
        lineWidth: 5,
        lineJoin: 'round',
        lineCap: 'round',
      ),
      enableInteraction: false,
    );
    await c.addCircleLayer(
      _meSource,
      'editor-me',
      const CircleLayerProperties(
        circleRadius: 7,
        circleColor: MapConfig.driverColor,
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 2.5,
      ),
      enableInteraction: false,
    );
    await c.addCircleLayer(
      _markerSource,
      'editor-markers',
      const CircleLayerProperties(
        circleRadius: [
          'match',
          ['get', 'kind'],
          'via',
          7,
          10,
        ],
        circleColor: [
          'match',
          ['get', 'kind'],
          'start',
          MapConfig.originColor,
          'destination',
          MapConfig.destinationColor,
          'via',
          MapConfig.routeColor,
          'stopOffRoute',
          '#9E9E9E',
          '#E65100',
        ],
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ),
      enableInteraction: false,
    );
    await c.addSymbolLayer(
      _markerSource,
      'editor-marker-labels',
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
      enableInteraction: false,
    );
    if (!mounted) return;
    setState(() => _ready = true);
    await _fit(animate: false);
  }

  /// Frames the line, else the markers, else the phone's position.
  Future<void> _fit({bool animate = true}) async {
    final c = _controller;
    if (c == null) return;
    final points = <GeoPoint>[
      ...?widget.line,
      for (final m in widget.markers) m.point,
    ];
    if (points.isEmpty) {
      final me = widget.myLocation;
      if (me == null) return;
      _framed = true;
      await c.moveCamera(
        CameraUpdate.newLatLngZoom(LatLng(me.latitude, me.longitude), 14),
      );
      return;
    }
    _framed = true;
    if (points.length == 1) {
      final p = points.first;
      await c.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(p.latitude, p.longitude), 14),
      );
      return;
    }
    final b = GeoBounds.around(points)!;
    final update = CameraUpdate.newLatLngBounds(
      LatLngBounds(
        southwest: LatLng(b.southWest.latitude, b.southWest.longitude),
        northeast: LatLng(b.northEast.latitude, b.northEast.longitude),
      ),
      left: 48,
      top: 48,
      right: 48,
      bottom: 48 + widget.bottomInset,
    );
    if (animate) {
      await c.animateCamera(update);
    } else {
      await c.moveCamera(update);
    }
  }

  Future<void> _goToMe() async {
    final me = widget.myLocation;
    final c = _controller;
    if (me == null || c == null) return;
    await c.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(me.latitude, me.longitude), 15),
    );
  }

  @override
  Widget build(BuildContext context) {
    final india = GeoBounds.india;
    return Stack(
      children: [
        Positioned.fill(
          child: MapLibreMap(
            styleString: MapConfig.styleUrl,
            initialCameraPosition: CameraPosition(
              target: LatLng(
                (india.southWest.latitude + india.northEast.latitude) / 2,
                (india.southWest.longitude + india.northEast.longitude) / 2,
              ),
              zoom: 4,
            ),
            onMapCreated: (c) => _controller = c,
            onStyleLoadedCallback: _onStyleLoaded,
            onMapClick: (_, latLng) =>
                widget.onTap(GeoPoint(latLng.latitude, latLng.longitude)),
            tiltGesturesEnabled: false,
            attributionEnabled: true,
            myLocationEnabled: false,
          ),
        ),
        Positioned(
          right: 12,
          bottom: 12 + widget.bottomInset,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.small(
                heroTag: null,
                tooltip: 'Show everything',
                onPressed: _ready ? _fit : null,
                child: const Icon(Icons.zoom_out_map),
              ),
              if (widget.myLocation != null) ...[
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: null,
                  tooltip: 'My location',
                  onPressed: _ready ? _goToMe : null,
                  child: const Icon(Icons.my_location),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
