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
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Make your own route: tap New route, then tap the map for '
                  'the start, the destination and your stops.',
                  textAlign: TextAlign.center,
                ),
              ),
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
    return Card(
      color: selected ? theme.colorScheme.secondaryContainer : null,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        leading: Icon(
          selected ? Icons.radio_button_checked : Icons.radio_button_off,
          color: selected ? theme.colorScheme.primary : null,
        ),
        title: Text(def.name),
        subtitle: Text(
          [
            own
                ? 'Your route'
                : (def.testMode ? 'Test route' : 'Company route'),
            Formatters.distance(bundle.distanceMeters),
            '${bundle.stops.length} stop(s)',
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
                  PopupMenuItem(value: 'route', child: Text('Edit route')),
                  PopupMenuItem(value: 'stops', child: Text('Edit stops')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              )
            : null,
      ),
    );
  }
}
