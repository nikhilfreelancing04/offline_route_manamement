/// Map rendering configuration.
///
/// OpenFreeMap: free, no API key, commercial use allowed. Attribution
/// ("© OpenMapTiles Data from OpenStreetMap") is shown by the map's
/// attribution button and must not be disabled.
abstract final class MapConfig {
  static const String styleUrl = 'https://tiles.openfreemap.org/styles/liberty';

  /// Font available in the Liberty style's glyph set, used for stop labels.
  static const List<String> labelFont = ['Noto Sans Regular'];

  /// Route line colour (matches the app's primary seed colour).
  static const String routeColor = '#1565C0';
  static const String routeCasingColor = '#FFFFFF';

  static const String destinationColor = '#C62828';
  static const String originColor = '#2E7D32';

  /// Driver position puck.
  static const String driverColor = '#00897B';
}
