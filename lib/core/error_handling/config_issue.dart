/// Severity of a configuration problem.
enum IssueSeverity {
  /// The configuration cannot be used; journeys are blocked.
  error,

  /// The configuration loads but something needs attention.
  warning,
}

/// One problem found in a static configuration file, with enough location
/// information for a non-developer to find and fix it.
class ConfigIssue {
  const ConfigIssue({
    required this.severity,
    required this.file,
    required this.path,
    required this.message,
  });

  const ConfigIssue.error(this.file, this.path, this.message)
    : severity = IssueSeverity.error;

  const ConfigIssue.warning(this.file, this.path, this.message)
    : severity = IssueSeverity.warning;

  final IssueSeverity severity;

  /// Asset path relative to `assets/data/`, e.g. `stops/x_stops.json`.
  final String file;

  /// JSON path inside the file, e.g. `stops[2].latitude`. Empty for the file.
  final String path;

  final String message;

  bool get isError => severity == IssueSeverity.error;

  @override
  String toString() {
    final where = path.isEmpty ? file : '$file → $path';
    return '[${severity.name.toUpperCase()}] $where: $message';
  }
}
