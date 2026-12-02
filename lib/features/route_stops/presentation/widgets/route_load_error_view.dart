import 'package:material_ui/material_ui.dart';

import '../../data/route_repository.dart';

/// Shown when route configuration cannot be loaded at all.
class RouteLoadErrorView extends StatelessWidget {
  const RouteLoadErrorView({super.key, required this.error});
  final Object error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lines = error is RouteIndexException
        ? (error as RouteIndexException).issues.map((i) => i.toString())
        : [error.toString()];
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.report_problem_outlined,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Route data could not be loaded',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            for (final l in lines)
              Text(
                l,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}
