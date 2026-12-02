import '../../../core/database/tables.dart';

/// Lifecycle of one stop within a journey.
enum JourneyStopState {
  pending(StopState.pending),
  notified(StopState.notified),
  arrived(StopState.arrived),
  completed(StopState.completed),
  skipped(StopState.skipped),
  cancelled(StopState.cancelled);

  const JourneyStopState(this.dbValue);
  final String dbValue;

  bool get isFinal => this == completed || this == skipped || this == cancelled;

  static JourneyStopState fromDb(String value) =>
      values.firstWhere((s) => s.dbValue == value);
}
