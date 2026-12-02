import 'package:material_ui/material_ui.dart';

import '../../../../core/gps/location_fix.dart';

/// Explains a missing location permission and offers the fix.
class LocationAccessCard extends StatelessWidget {
  const LocationAccessCard({
    super.key,
    required this.access,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final LocationAccess access;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (title, body, settings) = switch (access) {
      LocationAccess.serviceDisabled => (
        'Location is off',
        'Turn on the phone\'s location to follow the route.',
        true,
      ),
      LocationAccess.deniedForever => (
        'Location permission blocked',
        'Open the app settings and allow location for Driver Navigation.',
        true,
      ),
      LocationAccess.approximateOnly => (
        'Precise location needed',
        'Approximate location is too coarse to follow the route or alert '
            'before stops. Allow precise location in the app settings.',
        true,
      ),
      _ => (
        'Location permission needed',
        'Driver Navigation uses your location only on this phone, to follow '
            'the route and alert you before stops.',
        false,
      ),
    };
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.location_off, size: 56, color: theme.colorScheme.error),
        const SizedBox(height: 16),
        Text(
          title,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(body, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: settings ? onOpenSettings : onRetry,
          child: Text(settings ? 'Open settings' : 'Allow location'),
        ),
        if (settings)
          TextButton(onPressed: onRetry, child: const Text('Check again')),
      ],
    );
  }
}
