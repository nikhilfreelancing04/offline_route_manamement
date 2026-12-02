/// Display formatting helpers. Pure functions, no business logic.
abstract final class Formatters {
  static String distance(double? meters) {
    if (meters == null) return '—';
    if (meters < 1000) return '${meters.round()} m';
    final km = meters / 1000;
    return km >= 100 ? '${km.round()} km' : '${km.toStringAsFixed(1)} km';
  }
}
