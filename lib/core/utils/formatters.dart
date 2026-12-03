/// Display formatting helpers. Pure functions, no business logic.
abstract final class Formatters {
  static String distance(double? meters) {
    if (meters == null) return '—';
    if (meters < 1000) return '${meters.round()} m';
    final km = meters / 1000;
    return km >= 100 ? '${km.round()} km' : '${km.toStringAsFixed(1)} km';
  }

  /// e.g. 45 min, 1 h 20 min.
  static String duration(double seconds) {
    final minutes = (seconds / 60).round();
    if (minutes < 60) return '$minutes min';
    final h = minutes ~/ 60, m = minutes % 60;
    return m == 0 ? '$h h' : '$h h $m min';
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// 24-hour local time, e.g. 08:05.
  static String time(DateTime t) {
    final l = t.toLocal();
    return '${_two(l.hour)}:${_two(l.minute)}';
  }

  /// e.g. 2 Dec 2026, 08:05.
  static String dateTime(DateTime t) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final l = t.toLocal();
    return '${l.day} ${months[l.month - 1]} ${l.year}, ${time(l)}';
  }
}
