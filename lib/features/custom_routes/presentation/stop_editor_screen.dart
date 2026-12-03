import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/navigation_engine/geo_point.dart';
import '../../../core/utils/formatters.dart';
import '../../navigation/presentation/navigation_providers.dart';
import '../../route_map/presentation/map_providers.dart';
import '../../route_stops/domain/route_stop.dart';
import '../data/custom_route_files.dart';
import '../domain/custom_route_draft.dart';
import '../domain/stop_position_check.dart';
import 'custom_route_providers.dart';
import 'widgets/editor_map_view.dart';

/// Add, change, move and remove the stops of a driver route by tapping the
/// map.
class StopEditorScreen extends ConsumerStatefulWidget {
  const StopEditorScreen({super.key, required this.routeId});
  final String routeId;

  @override
  ConsumerState<StopEditorScreen> createState() => _StopEditorScreenState();
}

class _StopEditorScreenState extends ConsumerState<StopEditorScreen> {
  /// Set while the driver is choosing a new position for this stop.
  String? _movingStopId;

  StopEditorController get _controller =>
      ref.read(stopEditorProvider(widget.routeId).notifier);

  Future<void> _onTap(GeoPoint point) async {
    final moving = _movingStopId;
    if (moving != null) {
      setState(() => _movingStopId = null);
      final stop = ref
          .read(stopEditorProvider(widget.routeId))
          .stops
          .where((s) => s.id == moving)
          .firstOrNull;
      if (stop != null) await _edit(stop.copyWith(point: point), isNew: false);
      return;
    }
    await _edit(_controller.newStopAt(point), isNew: true);
  }

  Future<void> _edit(CustomStop stop, {required bool isNew}) async {
    final result = await showModalBottomSheet<_StopFormResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          _StopForm(stop: stop, isNew: isNew, check: _controller.check),
    );
    if (result == null || !mounted) return;
    switch (result) {
      case _Save(:final stop):
        await _controller.upsert(stop);
      case _Delete():
        await _controller.remove(stop.id);
      case _Move():
        setState(() => _movingStopId = stop.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(stopEditorProvider(widget.routeId));
    final theme = Theme.of(context);
    final me =
        ref.watch(livePositionProvider).value?.point ??
        ref.watch(lastKnownPositionProvider).value?.point;

    final checks = <String, StopPositionCheck?>{
      for (final s in state.stops) s.id: _controller.check(s.point),
    };
    final ordered = [...state.stops]
      ..sort(
        (a, b) => (checks[a.id]?.chainageMeters ?? 0).compareTo(
          checks[b.id]?.chainageMeters ?? 0,
        ),
      );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Route stops'),
        actions: [
          TextButton(
            onPressed: () => context.canPop() ? context.pop() : context.go('/'),
            child: const Text('Done'),
          ),
        ],
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _EditorHint(
                  moving: _movingStopId != null,
                  onCancelMove: () => setState(() => _movingStopId = null),
                ),
                Expanded(
                  flex: 3,
                  child: ref.watch(mapRenderingEnabledProvider)
                      ? EditorMapView(
                          onTap: _onTap,
                          line: state.route?.points,
                          myLocation: me,
                          markers: [
                            for (var i = 0; i < ordered.length; i++)
                              EditorMarker(
                                point: ordered[i].point,
                                kind: (checks[ordered[i].id]?.onRoute ?? false)
                                    ? EditorMarkerKind.stop
                                    : EditorMarkerKind.stopOffRoute,
                                label: '${i + 1}. ${ordered[i].name}',
                              ),
                          ],
                        )
                      : const ColoredBox(color: Color(0xFFE0E0E0)),
                ),
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      state.error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                _ListHeader(
                  count: ordered.length,
                  onAddHere: me == null ? null : () => _onTap(me),
                ),
                Expanded(
                  flex: 2,
                  child: ordered.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.touch_app_outlined,
                                  size: 36,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'No stops yet. Tap the map to add one.',
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: ordered.length,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, indent: 72),
                          itemBuilder: (context, i) {
                            final s = ordered[i];
                            final c = checks[s.id];
                            final onRoute = c?.onRoute ?? false;
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: onRoute
                                    ? theme.colorScheme.primaryContainer
                                    : theme.colorScheme.errorContainer,
                                child: Text('${i + 1}'),
                              ),
                              title: Text(s.name),
                              subtitle: Text(
                                [
                                  s.category.label,
                                  if (s.mandatory) 'Mandatory',
                                  if (c != null)
                                    onRoute
                                        ? '${Formatters.distance(c.chainageMeters)} from start'
                                        : 'Off route: no alert',
                                ].join(' · '),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _edit(s, isNew: false),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _EditorHint extends StatelessWidget {
  const _EditorHint({required this.moving, required this.onCancelMove});
  final bool moving;
  final VoidCallback onCancelMove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = moving ? scheme.tertiaryContainer : scheme.primaryContainer;
    final fg = moving ? scheme.onTertiaryContainer : scheme.onPrimaryContainer;
    return Container(
      width: double.infinity,
      color: bg,
      padding: EdgeInsets.fromLTRB(16, moving ? 2 : 10, 8, moving ? 2 : 10),
      child: Row(
        children: [
          Icon(moving ? Icons.open_with : Icons.touch_app, color: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              moving
                  ? 'Tap the map at the stop\'s new position.'
                  : 'Tap the map where the vehicle stops. Stops within '
                        '${Formatters.distance(CustomRouteFiles.stopCorridorMeters)} '
                        'of the blue line alert you.',
              style: TextStyle(color: fg, fontWeight: FontWeight.w500),
            ),
          ),
          if (moving)
            TextButton(onPressed: onCancelMove, child: const Text('Cancel')),
        ],
      ),
    );
  }
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({required this.count, required this.onAddHere});
  final int count;
  final VoidCallback? onAddHere;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              count == 0 ? 'Stops' : 'Stops ($count)',
              style: theme.textTheme.titleMedium,
            ),
          ),
          if (onAddHere != null)
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                textStyle: const TextStyle(fontSize: 14),
              ),
              onPressed: onAddHere,
              icon: const Icon(Icons.my_location, size: 18),
              label: const Text('Add stop where I am'),
            ),
        ],
      ),
    );
  }
}

sealed class _StopFormResult {
  const _StopFormResult();
}

class _Save extends _StopFormResult {
  const _Save(this.stop);
  final CustomStop stop;
}

class _Delete extends _StopFormResult {
  const _Delete();
}

class _Move extends _StopFormResult {
  const _Move();
}

class _StopForm extends StatefulWidget {
  const _StopForm({
    required this.stop,
    required this.isNew,
    required this.check,
  });

  final CustomStop stop;
  final bool isNew;
  final StopPositionCheck? Function(GeoPoint) check;

  @override
  State<_StopForm> createState() => _StopFormState();
}

class _StopFormState extends State<_StopForm> {
  late CustomStop _stop = widget.stop;
  late final _name = TextEditingController(text: widget.stop.name);

  static const _alertDistances = [500.0, 1000.0, 2000.0, 3000.0];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final check = widget.check(_stop.point);
    final onRoute = check?.onRoute ?? false;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.isNew ? 'New stop' : 'Edit stop',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (check != null)
              Card(
                color: onRoute
                    ? theme.colorScheme.primaryContainer
                    : theme.colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        onRoute
                            ? '${Formatters.distance(check.distanceFromRouteMeters)} from the route, '
                                  '${Formatters.distance(check.chainageMeters)} from the start.'
                            : '${Formatters.distance(check.distanceFromRouteMeters)} from the route: '
                                  'too far to alert during a journey.',
                        style: TextStyle(
                          color: onRoute
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onErrorContainer,
                        ),
                      ),
                      if (!onRoute)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => setState(
                              () => _stop = _stop.copyWith(
                                point: check.nearestRoutePoint,
                              ),
                            ),
                            icon: const Icon(Icons.call_merge),
                            label: const Text('Move onto the route'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              autofocus: widget.isNew,
              decoration: const InputDecoration(labelText: 'Stop name'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            Text('Type', style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final c in StopCategory.values)
                  ChoiceChip(
                    label: Text(c.label),
                    selected: _stop.category == c,
                    onSelected: (_) =>
                        setState(() => _stop = _stop.copyWith(category: c)),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mandatory stop'),
              subtitle: const Text(
                'The journey asks the driver if this stop is passed',
              ),
              value: _stop.mandatory,
              onChanged: (v) =>
                  setState(() => _stop = _stop.copyWith(mandatory: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Alert before this stop'),
              value: _stop.notificationEnabled,
              onChanged: (v) => setState(
                () => _stop = _stop.copyWith(notificationEnabled: v),
              ),
            ),
            if (_stop.notificationEnabled)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final d in _alertDistances)
                    ChoiceChip(
                      label: Text('${Formatters.distance(d)} before'),
                      selected:
                          (_alertDistances.contains(
                                _stop.notificationRadiusMeters,
                              )
                              ? _stop.notificationRadiusMeters
                              : 1000) ==
                          d,
                      onSelected: (_) => setState(
                        () =>
                            _stop = _stop.copyWith(notificationRadiusMeters: d),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (!widget.isNew) ...[
                  IconButton(
                    tooltip: 'Delete stop',
                    onPressed: () => _confirmDelete(context),
                    icon: Icon(
                      Icons.delete_outline,
                      color: theme.colorScheme.error,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.pop(context, const _Move()),
                    icon: const Icon(Icons.open_with),
                    label: const Text('Move'),
                  ),
                ],
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(88, 44),
                  ),
                  onPressed: () {
                    final name = _name.text.trim();
                    Navigator.pop(
                      context,
                      _Save(
                        _stop.copyWith(
                          name: name.isEmpty ? widget.stop.name : name,
                        ),
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Delete ${_stop.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      Navigator.pop(context, const _Delete());
    }
  }
}
