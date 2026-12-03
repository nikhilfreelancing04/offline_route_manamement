import 'package:material_ui/material_ui.dart';

/// The app icon, for app bars and the About dialog.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 32});
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.22),
    child: Image.asset(
      'assets/branding/logo.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Driver Navigation',
    ),
  );
}

/// App name and version shown in the About dialog. Keep the version in
/// step with `version:` in pubspec.yaml.
abstract final class AppInfo {
  static const String name = 'Driver Navigation';
  static const String version = '1.0.0';
}

void showAppAbout(BuildContext context) => showAboutDialog(
  context: context,
  applicationName: AppInfo.name,
  applicationVersion: 'Version ${AppInfo.version}',
  applicationIcon: const AppLogo(size: 48),
  children: const [
    SizedBox(height: 8),
    Text(
      'Offline route following with automatic stop alerts. Works without '
      'internet once the route map is downloaded. Route following only: no '
      'turn-by-turn directions.',
    ),
    SizedBox(height: 12),
    Text('Map data © OpenStreetMap contributors · Tiles: OpenFreeMap'),
  ],
);
