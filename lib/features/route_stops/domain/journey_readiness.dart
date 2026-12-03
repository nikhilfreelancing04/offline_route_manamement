import 'route_bundle.dart';

enum ReadinessCheck {
  configurationValid('Route and stop files are valid'),
  routeGeometry('Approved route geometry is loaded'),
  routeApproved('Route is approved for navigation'),
  mandatoryStops('Mandatory stops have verified coordinates'),
  alertableStops('At least one stop can trigger alerts');

  const ReadinessCheck(this.label);
  final String label;
}

class ReadinessItem {
  const ReadinessItem(this.check, {required this.passed, this.detail});
  final ReadinessCheck check;
  final bool passed;
  final String? detail;
}

/// Whether a journey may start. Phase 2 covers route data only; offline map,
/// GPS and permission checks are added in later phases.
class JourneyReadiness {
  const JourneyReadiness(this.items);

  factory JourneyReadiness.evaluate(RouteBundle bundle) {
    final errorCount = bundle.issues.where((i) => i.isError).length;
    final mandatory = bundle.stops.where((s) => s.mandatory).toList();
    final missingMandatory = mandatory.where((s) {
      final placement = bundle.placements[s.id];
      return !bundle.isStopUsable(s) ||
          placement == null ||
          !placement.onCorridor;
    }).toList();
    final alertable = bundle.stops.where((s) {
      final p = bundle.placements[s.id];
      return bundle.isStopUsable(s) &&
          s.notificationEnabled &&
          p != null &&
          p.onCorridor;
    }).length;

    return JourneyReadiness([
      ReadinessItem(
        ReadinessCheck.configurationValid,
        passed: errorCount == 0,
        detail: errorCount == 0 ? null : '$errorCount error(s) in route data',
      ),
      ReadinessItem(
        ReadinessCheck.routeGeometry,
        passed: bundle.hasGeometry,
        detail: bundle.hasGeometry
            ? null
            : 'Waiting for ${bundle.definition.geometry.sourceFile}',
      ),
      ReadinessItem(
        ReadinessCheck.routeApproved,
        passed:
            bundle.definition.approved ||
            bundle.definition.testMode ||
            bundle.definition.createdByDriver,
        detail: bundle.definition.approved
            ? null
            : bundle.definition.createdByDriver
            ? 'Your route, created on this phone'
            : (bundle.definition.testMode
                  ? 'TEST MODE: route not company-approved'
                  : 'Set "approved": true once the geometry is confirmed'),
      ),
      ReadinessItem(
        ReadinessCheck.mandatoryStops,
        passed: missingMandatory.isEmpty,
        detail: missingMandatory.isEmpty
            ? null
            : 'Not ready: ${missingMandatory.map((s) => s.name).join(', ')}',
      ),
      ReadinessItem(
        ReadinessCheck.alertableStops,
        passed: alertable > 0,
        detail: alertable > 0
            ? '$alertable stop(s) will alert'
            : (bundle.definition.createdByDriver
                  ? 'Add a stop on the route line'
                  : 'No verified stops on the route yet'),
      ),
    ]);
  }

  final List<ReadinessItem> items;

  bool get canStartJourney => items.every((i) => i.passed);
  List<ReadinessItem> get blockers => items.where((i) => !i.passed).toList();
}
