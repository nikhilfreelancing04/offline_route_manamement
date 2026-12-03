import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../route_stops/domain/route_bundle.dart';
import '../../route_stops/presentation/route_providers.dart';
import '../../route_stops/presentation/widgets/route_load_error_view.dart';
import 'custom_route_providers.dart';

/// All routes: company routes and the driver's own. Pick one for the
/// dashboard, create a new one, or edit and delete your own.
class RoutesScreen extends ConsumerWidget {
  const RoutesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes = ref.watch(routesProvider);
    final current = ref.watch(primaryRouteProvider).value?.definition.routeId;
    return Scaffold(
      appBar: AppBar(title: const Text('Routes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/routes/new'),
        icon: const Icon(Icons.add_road),
        label: const Text('New route'),
      ),
      body: routes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => RouteLoadErrorView(error: e),
        data: (result) => ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
          children: [
            for (final r in result.routes)
              _RouteTile(bundle: r, selected: r.definition.routeId == current),
            if (result.routes.every((r) => !r.definition.createdByDriver))
              const _MakeYourOwnHint(),
          ],
        ),
      ),
    );
  }
}

class _RouteTile extends ConsumerWidget {
  const _RouteTile({required this.bundle, required this.selected});
  final RouteBundle bundle;
  final bool selected;

  Future<void> _show(BuildContext context, Future<String?> action) async {
    final error = await action;
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final def = bundle.definition;
    final theme = Theme.of(context);
    final own = def.createdByDriver;
    final actions = ref.read(routeActionsProvider);
    final scheme = theme.colorScheme;
    return Card(
      color: selected ? scheme.secondaryContainer : null,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: scheme.primary, width: 1.5),
            )
          : null,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
        leading: CircleAvatar(
          backgroundColor: selected
              ? scheme.primary
              : scheme.surfaceContainerHighest,
          foregroundColor: selected
              ? scheme.onPrimary
              : scheme.onSurfaceVariant,
          child: Icon(selected ? Icons.check : Icons.route),
        ),
        title: Text(
          def.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          [
            own
                ? 'Your route'
                : (def.testMode ? 'Test route' : 'Company route'),
            Formatters.distance(bundle.distanceMeters),
            '${bundle.stops.length} '
                '${bundle.stops.length == 1 ? 'stop' : 'stops'}',
          ].join(' · '),
        ),
        onTap: () async {
          final error = await actions.select(def.routeId);
          if (!context.mounted) return;
          if (error != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(error)));
          } else {
            context.pop();
          }
        },
        trailing: own
            ? PopupMenuButton<String>(
                onSelected: (v) async {
                  switch (v) {
                    case 'route':
                      await context.push('/route/${def.routeId}/edit');
                    case 'stops':
                      await context.push('/route/${def.routeId}/stops');
                    case 'delete':
                      final yes = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: Text('Delete "${def.name}"?'),
                          content: const Text(
                            'The route, its stops and its offline map are '
                            'removed. Past journeys stay in the history.',
                          ),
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
                        await _show(context, actions.delete(def.routeId));
                      }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'stops',
                    child: ListTile(
                      leading: Icon(Icons.add_location_alt_outlined),
                      title: Text('Add or edit stops'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'route',
                    child: ListTile(
                      leading: Icon(Icons.edit_road),
                      title: Text('Edit route'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Delete'),
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

class _MakeYourOwnHint extends StatelessWidget {
  const _MakeYourOwnHint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        children: [
          Icon(Icons.add_road, size: 40, color: theme.colorScheme.primary),
          const SizedBox(height: 8),
          Text('Make your own route', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap New route, pick the start and destination on the map, '
            'then tap the map to add your stops.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
