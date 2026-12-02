import 'corridor_planner.dart';

/// A region stored in the offline tile database.
class StoredRegion {
  const StoredRegion({required this.id, required this.metadata});
  final int id;
  final Map<String, dynamic> metadata;

  String? get routeId => metadata['route_id'] as String?;
  String? get packageVersion => metadata['package_version'] as String?;
  String? get regionKey => metadata['region_key'] as String?;
}

class RegionProgress {
  const RegionProgress({
    required this.isComplete,
    required this.completedResources,
    required this.requiredResources,
    required this.completedBytes,
  });
  final bool isComplete;
  final int completedResources;
  final int requiredResources;
  final int completedBytes;

  double get fraction => requiredResources == 0
      ? (isComplete ? 1 : 0)
      : (completedResources / requiredResources).clamp(0, 1).toDouble();
}

sealed class RegionDownloadEvent {
  const RegionDownloadEvent();
}

class RegionDownloadProgress extends RegionDownloadEvent {
  const RegionDownloadProgress(this.progress);
  final RegionProgress progress;
}

class RegionDownloadDone extends RegionDownloadEvent {
  const RegionDownloadDone();
}

class RegionDownloadFailed extends RegionDownloadEvent {
  const RegionDownloadFailed(this.code, this.message);
  final String code;
  final String message;
}

/// Offline tile database operations. Implemented with MapLibre on device and
/// with an in-memory fake in tests.
abstract interface class OfflineTileStore {
  Future<void> configure({
    required String userAgent,
    required int maxParallelRequests,
    required int tileCountLimit,
  });

  Future<List<StoredRegion>> listRegions();

  Future<RegionProgress> progress(int regionId);

  /// Starts downloading [region]; events arrive on [onEvent] until
  /// [RegionDownloadDone] or [RegionDownloadFailed]. Returns the region id.
  Future<int> download(
    PlannedRegion region, {
    required String styleUrl,
    required Map<String, dynamic> metadata,
    required void Function(RegionDownloadEvent event) onEvent,
  });

  Future<void> pause(int regionId);

  Future<void> delete(int regionId);
}

/// A tile database call failed before a download started.
class StoreOperationFailed implements Exception {
  const StoreOperationFailed(this.code, this.message);
  final String code;
  final String message;

  @override
  String toString() => 'StoreOperationFailed($code, $message)';
}
