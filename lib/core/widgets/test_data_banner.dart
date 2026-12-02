import 'package:material_ui/material_ui.dart';

/// Shown wherever a route in test mode is used, so nobody mistakes
/// map-sourced test data for the approved company route.
class TestDataBanner extends StatelessWidget {
  const TestDataBanner({super.key, this.note});
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.error,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Text(
          'TEST DATA · ${note ?? 'route and stops are not company-approved'}',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onError,
          ),
        ),
      ),
    );
  }
}
