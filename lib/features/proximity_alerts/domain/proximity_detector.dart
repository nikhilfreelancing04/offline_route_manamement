import '../../../core/navigation_engine/geo_math.dart';
import '../../../core/navigation_engine/geo_point.dart';
import '../../journeys/domain/journey_stop_state.dart';

/// A stop as the detector sees it during a journey.
class TrackedStop {
  const TrackedStop({
    required this.stopId,
    required this.sequence,
    required this.chainageMeters,
    required this.point,
    required this.state,
    required this.mandatory,
    required this.notificationEnabled,
    required this.notificationRadiusMeters,
    required this.arrivalRadiusMeters,
  });

  final String stopId;
  final int sequence;
  final double chainageMeters;

  /// Vehicle entrance if known, else the stop location.
  final GeoPoint point;
  final JourneyStopState state;
  final bool mandatory;
  final bool notificationEnabled;
  final double notificationRadiusMeters;
  final double arrivalRadiusMeters;

  TrackedStop withState(JourneyStopState s) => TrackedStop(
    stopId: stopId,
    sequence: sequence,
    chainageMeters: chainageMeters,
    point: point,
    state: s,
    mandatory: mandatory,
    notificationEnabled: notificationEnabled,
    notificationRadiusMeters: notificationRadiusMeters,
    arrivalRadiusMeters: arrivalRadiusMeters,
  );
}

enum TransitionKind {
  /// Entered the notification radius along the route: "1 km ahead".
  approach,

  /// Within the arrival radius along the route and in a straight line.
  arrival,

  /// An optional stop was passed by [ProximityDetector.passedMeters].
  autoSkip,

  /// A mandatory stop was passed; the driver must confirm a skip. No state
  /// change.
  passedMandatory,
}

class StopTransition {
  const StopTransition({
    required this.stopId,
    required this.from,
    required this.to,
    required this.kind,
    required this.alongRouteMeters,
  });

  final String stopId;
  final JourneyStopState from;
  final JourneyStopState to;
  final TransitionKind kind;
  final double alongRouteMeters;
}

/// Decides stop alerts from the driver's position along the route.
///
/// Distances are measured along the route (chainage), not in a straight
/// line, so a pump across a divided highway does not alert early. Each
/// trigger needs [confirmFixes] consecutive fixes so one noisy fix cannot
/// cause an alert. Callers pass only accepted, on-route fixes.
class ProximityDetector {
  ProximityDetector({this.confirmFixes = 2, this.passedMeters = 300});

  final int confirmFixes;
  final double passedMeters;

  final Map<String, int> _approachHits = {};
  final Map<String, int> _arrivalHits = {};
  final Set<String> _reportedPassed = {};

  List<StopTransition> evaluate({
    required Iterable<TrackedStop> stops,
    required double driverChainage,
    required GeoPoint position,
  }) {
    final out = <StopTransition>[];
    final ordered = stops.toList()
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    for (final s in ordered) {
      if (s.state.isFinal || s.state == JourneyStopState.arrived) {
        _approachHits.remove(s.stopId);
        _arrivalHits.remove(s.stopId);
        continue;
      }
      final along = s.chainageMeters - driverChainage;

      // Arrival first: a stop reached directly gets no late approach alert.
      final straight = GeoMath.haversineMeters(position, s.point);
      final arriving =
          along <= s.arrivalRadiusMeters &&
          along >= -s.arrivalRadiusMeters &&
          straight <= s.arrivalRadiusMeters;
      if (_count(_arrivalHits, s.stopId, arriving)) {
        out.add(
          StopTransition(
            stopId: s.stopId,
            from: s.state,
            to: JourneyStopState.arrived,
            kind: TransitionKind.arrival,
            alongRouteMeters: along,
          ),
        );
        _approachHits.remove(s.stopId);
        continue;
      }

      if (s.state == JourneyStopState.pending && s.notificationEnabled) {
        final approaching =
            along <= s.notificationRadiusMeters &&
            along > s.arrivalRadiusMeters;
        if (_count(_approachHits, s.stopId, approaching)) {
          out.add(
            StopTransition(
              stopId: s.stopId,
              from: s.state,
              to: JourneyStopState.notified,
              kind: TransitionKind.approach,
              alongRouteMeters: along,
            ),
          );
          continue;
        }
      }

      if (along < -passedMeters) {
        if (!s.mandatory) {
          out.add(
            StopTransition(
              stopId: s.stopId,
              from: s.state,
              to: JourneyStopState.skipped,
              kind: TransitionKind.autoSkip,
              alongRouteMeters: along,
            ),
          );
        } else if (_reportedPassed.add(s.stopId)) {
          out.add(
            StopTransition(
              stopId: s.stopId,
              from: s.state,
              to: s.state,
              kind: TransitionKind.passedMandatory,
              alongRouteMeters: along,
            ),
          );
        }
      }
    }
    return out;
  }

  /// Counts consecutive hits; true exactly when the count reaches the
  /// threshold.
  bool _count(Map<String, int> hits, String id, bool hit) {
    if (!hit) {
      hits.remove(id);
      return false;
    }
    final n = (hits[id] ?? 0) + 1;
    hits[id] = n;
    return n == confirmFixes;
  }
}
