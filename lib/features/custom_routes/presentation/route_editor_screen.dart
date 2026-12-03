import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/utils/formatters.dart';
import '../../navigation/presentation/navigation_providers.dart';
import '../../route_map/presentation/map_providers.dart';
import 'custom_route_providers.dart';
import 'widgets/editor_map_view.dart';

/// Create or edit a driver route: tap the map for the start, the
/// destination and any points the route must pass through.
class RouteEditorScreen extends ConsumerStatefulWidget {
  const RouteEditorScreen({super.key, this.routeId});

  /// Null for a new route.
  final String? routeId;

  @override
  ConsumerState<RouteEditorScreen> createState() => _RouteEditorScreenState();
}

class _RouteEditorScreenState extends ConsumerState<RouteEditorScreen> {
  final _name = TextEditingController();
  final _startName = TextEditingController();
  final _destName = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _startName.dispose();
    _destName.dispose();
    super.dispose();
  }

  void _sync(TextEditingController c, String? value) {
    if (value != null && c.text != value) c.text = value;
  }

  Future<void> _save(RouteEditorController controller) async {
    final id = await controller.save();
    if (id == null || !mounted) return;
    // A new route goes straight on to its stops.
    if (widget.routeId == null) {
      context.pushReplacement('/route/$id/stops');
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = routeEditorProvider(widget.routeId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final theme = Theme.of(context);

    // Fill the text fields once the saved route has loaded.
    ref.listen(provider.select((s) => s.loading), (was, loading) {
      if (was == true && !loading) {
        final s = ref.read(provider);
        _sync(_name, s.name);
        _sync(_startName, s.start?.name);
        _sync(_destName, s.destination?.name);
      }
    });
    ref.listen(provider.select((s) => s.start?.name), (_, n) {
      if (_startName.text.isEmpty) _sync(_startName, n);
    });
    ref.listen(provider.select((s) => s.destination?.name), (_, n) {
      if (_destName.text.isEmpty) _sync(_destName, n);
    });

    final me =
        ref.watch(livePositionProvider).value?.point ??
        ref.watch(lastKnownPositionProvider).value?.point;

    final markers = <EditorMarker>[
      if (state.start case final s?)
        EditorMarker(
          point: s.point,
          kind: EditorMarkerKind.start,
          label: s.name,
        ),
      for (var i = 0; i < state.via.length; i++)
        EditorMarker(
          point: state.via[i],
          kind: EditorMarkerKind.via,
          label: 'Via ${i + 1}',
        ),
      if (state.destination case final d?)
        EditorMarker(
          point: d.point,
          kind: EditorMarkerKind.destination,
          label: d.name,
        ),
      for (final s in state.stops)
        EditorMarker(point: s.point, kind: EditorMarkerKind.stop),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routeId == null ? 'New route' : 'Edit route'),
        actions: [
          TextButton(
            onPressed: state.canSave ? () => _save(controller) : null,
            child: Text(widget.routeId == null ? 'Next' : 'Save'),
          ),
        ],
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: SegmentedButton<PickTarget>(
                    segments: [
                      const ButtonSegment(
                        value: PickTarget.start,
                        label: Text('Start'),
                        icon: Icon(Icons.trip_origin),
                      ),
                      const ButtonSegment(
                        value: PickTarget.destination,
                        label: Text('Destination'),
                        icon: Icon(Icons.place),
                      ),
                      ButtonSegment(
                        value: PickTarget.via,
                        label: const Text('Via'),
                        icon: const Icon(Icons.alt_route),
                        enabled: state.hasEnds,
                      ),
                    ],
                    selected: {state.target},
                    showSelectedIcon: false,
                    onSelectionChanged: (s) => controller.setTarget(s.first),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    _hint(state.target),
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: ref.watch(mapRenderingEnabledProvider)
                      ? EditorMapView(
                          onTap: controller.pick,
                          line: state.road?.points,
                          markers: markers,
                          myLocation: me,
                        )
                      : const ColoredBox(color: Color(0xFFE0E0E0)),
                ),
                _Panel(
                  state: state,
                  controller: controller,
                  name: _name,
                  startName: _startName,
                  destName: _destName,
                  myLocation: me,
                ),
              ],
            ),
    );
  }

  static String _hint(PickTarget t) => switch (t) {
    PickTarget.start => 'Tap the map where the route starts.',
    PickTarget.destination => 'Tap the map where the route ends.',
    PickTarget.via =>
      'Optional: tap roads the route must use. The road route updates.',
  };
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.state,
    required this.controller,
    required this.name,
    required this.startName,
    required this.destName,
    required this.myLocation,
  });

  final RouteEditorState state;
  final RouteEditorController controller;
  final TextEditingController name;
  final TextEditingController startName;
  final TextEditingController destName;
  final GeoPoint? myLocation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final road = state.road;
    final status = state.routing
        ? 'Calculating the road route…'
        : state.routeError ??
              (road == null
                  ? (state.hasEnds
                        ? 'No road route yet.'
                        : 'Pick a start and a destination.')
                  : 'Road route: ${Formatters.distance(road.distanceMeters)}'
                        '${road.durationSeconds > 0 ? ', about ${Formatters.duration(road.durationSeconds)}' : ''}');
    return Material(
      elevation: 8,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.42,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (state.routing)
                      const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      Icon(
                        state.routeError != null
                            ? Icons.error_outline
                            : Icons.route,
                        size: 18,
                        color: state.routeError != null
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                      ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(status)),
                    if (state.routeError != null)
                      TextButton(
                        onPressed: controller.recalculate,
                        child: const Text('Retry'),
                      ),
                  ],
                ),
                if (state.saveError != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    state.saveError!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (myLocation != null)
                      ActionChip(
                        avatar: const Icon(Icons.my_location, size: 18),
                        label: const Text('Start at my location'),
                        onPressed: () {
                          controller.setTarget(PickTarget.start);
                          controller.pick(myLocation!);
                        },
                      ),
                    if (state.hasEnds)
                      ActionChip(
                        avatar: const Icon(Icons.swap_vert, size: 18),
                        label: const Text('Reverse'),
                        onPressed: controller.reverse,
                      ),
                    for (var i = 0; i < state.via.length; i++)
                      InputChip(
                        label: Text('Via ${i + 1}'),
                        onDeleted: () => controller.removeVia(i),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: name,
                  decoration: InputDecoration(
                    labelText: 'Route name',
                    hintText: state.effectiveName.isEmpty
                        ? 'e.g. Depot to Khed Shivapur'
                        : state.effectiveName,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: controller.setName,
                ),
                if (state.start != null) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: startName,
                    decoration: const InputDecoration(
                      labelText: 'Start name',
                      prefixIcon: Icon(Icons.trip_origin),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: controller.renameStart,
                  ),
                ],
                if (state.destination != null) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: destName,
                    decoration: const InputDecoration(
                      labelText: 'Destination name',
                      prefixIcon: Icon(Icons.place),
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: controller.renameDestination,
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  'The road route is calculated online once and saved on the '
                  'phone, so journeys and stop alerts work offline. Check '
                  'that it follows the roads you drive.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
