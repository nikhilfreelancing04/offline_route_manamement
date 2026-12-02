import 'dart:async';

import '../../../core/offline_storage/device_storage.dart';
import '../../route_stops/domain/route_bundle.dart';
import 'corridor_planner.dart';
import 'map_package.dart';
import 'offline_tile_store.dart';

enum OfflineMapState {
  /// Cannot plan a download: no route geometry or no map package.
  unavailable,
  notDownloaded,
  downloading,

  /// Some regions are downloaded (e.g. after an interrupted download).
  partial,

  /// Downloaded with an older package version; download again.
  outdated,
  ready,
  failed,
}

class OfflineMapStatus {
  const OfflineMapStatus({
    required this.state,
    this.plan,
    this.completedRegions = 0,
    this.progress = 0,
    this.downloadedBytes = 0,
    this.message,
    this.stalled = false,
  });

  final OfflineMapState state;
  final CorridorPlan? plan;
  final int completedRegions;

  /// Overall progress 0..1 across all regions.
  final double progress;
  final int downloadedBytes;

  /// Human-readable reason for unavailable/failed states.
  final String? message;

  /// True while a download has made no progress for a while, usually
  /// because the internet connection dropped. MapLibre retries on its own.
  final bool stalled;

  int get totalRegions => plan?.regions.length ?? 0;
  bool get isReady => state == OfflineMapState.ready;

  OfflineMapStatus copyWith({
    OfflineMapState? state,
    int? completedRegions,
    double? progress,
    int? downloadedBytes,
    String? message,
    bool? stalled,
  }) => OfflineMapStatus(
    state: state ?? this.state,
    plan: plan,
    completedRegions: completedRegions ?? this.completedRegions,
    progress: progress ?? this.progress,
    downloadedBytes: downloadedBytes ?? this.downloadedBytes,
    message: message ?? this.message,
    stalled: stalled ?? this.stalled,
  );
}

class InsufficientStorageException implements Exception {
  const InsufficientStorageException({
    required this.requiredBytes,
    required this.freeBytes,
  });
  final int requiredBytes;
  final int freeBytes;
}

class OfflineDownloadCancelled implements Exception {
  const OfflineDownloadCancelled();
}

class OfflineDownloadFailed implements Exception {
  const OfflineDownloadFailed(this.code, this.message);
  final String code;
  final String message;

  /// Message suitable for the driver.
  String get friendlyMessage {
    final m = message.toLowerCase();
    if (m.contains('unable to resolve host') ||
        m.contains('network') ||
        m.contains('connect') ||
        m.contains('timeout')) {
      return 'No internet connection. Connect and try again; '
          'downloaded parts are kept.';
    }
    if (code == 'TILE_COUNT_LIMIT_EXCEEDED') {
      return 'Map area too large for one download. '
          'Lower max_tiles_per_region in the map package.';
    }
    return 'Download failed ($code). Try again; downloaded parts are kept.';
  }
}

/// Plans, downloads, validates and deletes a route's offline map.
class OfflineMapService {
  OfflineMapService({
    required this.store,
    required this.storage,
    this.planner = const CorridorPlanner(),
    this.userAgent = 'DriverNavigationApp/1.0 (offline route map; Android)',
    this.stallAfter = const Duration(seconds: 30),
  });

  final OfflineTileStore store;
  final DeviceStorage storage;
  final CorridorPlanner planner;
  final String userAgent;

  /// How long a download may go without progress before it is reported as
  /// [OfflineMapStatus.stalled].
  final Duration stallAfter;

  /// Free space required on top of the estimate, for MapLibre's database
  /// overhead and the rest of the app.
  static const double storageSafetyFactor = 1.5;
  static const int storageReserveBytes = 100 * 1024 * 1024;

  Duration get _watchdogInterval {
    final ms = stallAfter.inMilliseconds ~/ 3;
    return Duration(milliseconds: ms < 10 ? 10 : ms);
  }

  bool _cancelRequested = false;
  int? _activeRegionId;
  Completer<void>? _activeDone;

  CorridorPlan? planFor(RouteBundle bundle, MapPackage? pkg) {
    final line = bundle.polyline;
    if (line == null || pkg == null) return null;
    return planner.plan(line, pkg);
  }

  Future<OfflineMapStatus> status(RouteBundle bundle, MapPackage? pkg) async {
    if (pkg == null) {
      return const OfflineMapStatus(
        state: OfflineMapState.unavailable,
        message: 'No map package configured for this route.',
      );
    }
    final plan = planFor(bundle, pkg);
    if (plan == null) {
      return const OfflineMapStatus(
        state: OfflineMapState.unavailable,
        message: 'Route geometry not supplied yet, so the map area is unknown.',
      );
    }

    final stored = (await store.listRegions())
        .where((r) => r.routeId == bundle.definition.routeId)
        .toList();
    if (stored.isEmpty) {
      return OfflineMapStatus(state: OfflineMapState.notDownloaded, plan: plan);
    }
    final current = stored
        .where((r) => r.packageVersion == pkg.packageVersion)
        .toList();
    if (current.isEmpty) {
      return OfflineMapStatus(state: OfflineMapState.outdated, plan: plan);
    }

    var complete = 0;
    var bytes = 0;
    var progressSum = 0.0;
    for (final planned in plan.regions) {
      final match = current.where((r) => r.regionKey == planned.key);
      if (match.isEmpty) continue;
      final p = await store.progress(match.first.id);
      bytes += p.completedBytes;
      progressSum += p.fraction;
      if (p.isComplete) complete++;
    }
    final total = plan.regions.length;
    return OfflineMapStatus(
      state: complete == total
          ? OfflineMapState.ready
          : (complete == 0 && progressSum == 0
                ? OfflineMapState.notDownloaded
                : OfflineMapState.partial),
      plan: plan,
      completedRegions: complete,
      progress: progressSum / total,
      downloadedBytes: bytes,
    );
  }

  /// Downloads every region not yet complete. Emits status updates on
  /// [onStatus]. Throws [InsufficientStorageException],
  /// [OfflineDownloadFailed] or [OfflineDownloadCancelled].
  Future<OfflineMapStatus> download(
    RouteBundle bundle,
    MapPackage pkg, {
    required void Function(OfflineMapStatus status) onStatus,
  }) async {
    _cancelRequested = false;
    final initial = await status(bundle, pkg);
    final plan = initial.plan;
    if (plan == null) return initial;

    final free = await storage.freeBytes();
    final needed =
        (plan.estimatedBytes * storageSafetyFactor).round() +
        storageReserveBytes -
        initial.downloadedBytes;
    if (free != null && free < needed) {
      throw InsufficientStorageException(
        requiredBytes: needed,
        freeBytes: free,
      );
    }

    await store.configure(
      userAgent: userAgent,
      maxParallelRequests: pkg.maxParallelRequests,
      tileCountLimit: pkg.maxTilesPerRegion * 4,
    );

    final routeId = bundle.definition.routeId;
    final stored = (await store.listRegions())
        .where((r) => r.routeId == routeId)
        .toList();

    // Remove regions from older packages.
    for (final r in stored.where(
      (r) => r.packageVersion != pkg.packageVersion,
    )) {
      await store.delete(r.id);
    }

    final total = plan.regions.length;
    var completed = 0;
    var bytesDone = 0;
    var current = initial.copyWith(state: OfflineMapState.downloading);
    onStatus(current);

    for (final planned in plan.regions) {
      if (_cancelRequested) throw const OfflineDownloadCancelled();

      final existing = stored.where(
        (r) =>
            r.packageVersion == pkg.packageVersion &&
            r.regionKey == planned.key,
      );
      if (existing.isNotEmpty) {
        final p = await store.progress(existing.first.id);
        if (p.isComplete) {
          completed++;
          bytesDone += p.completedBytes;
          current = current.copyWith(
            completedRegions: completed,
            progress: completed / total,
            downloadedBytes: bytesDone,
          );
          onStatus(current);
          continue;
        }
        // Interrupted earlier: start this region again. Tiles still in
        // MapLibre's ambient cache are served from disk, not the network.
        for (final r in existing) {
          await store.delete(r.id);
        }
      }

      final done = Completer<void>();
      var lastProgressAt = DateTime.now();
      var lastCompletedResources = -1;
      _activeDone = done;
      done.future
          .ignore(); // Errors are awaited below; avoid unhandled reports.
      final int regionId;
      try {
        regionId = await store.download(
          planned,
          styleUrl: pkg.styleUrl,
          metadata: {
            'route_id': routeId,
            'package_version': pkg.packageVersion,
            'region_key': planned.key,
          },
          onEvent: (event) {
            switch (event) {
              case RegionDownloadProgress(:final progress):
                final moved =
                    progress.completedResources != lastCompletedResources;
                if (moved) {
                  lastCompletedResources = progress.completedResources;
                  lastProgressAt = DateTime.now();
                }
                current = current.copyWith(
                  stalled: moved ? false : null,
                  progress: (completed + progress.fraction) / total,
                  downloadedBytes: bytesDone + progress.completedBytes,
                );
                onStatus(current);
              case RegionDownloadDone():
                if (!done.isCompleted) done.complete();
              case RegionDownloadFailed(:final code, :final message):
                if (!done.isCompleted) {
                  done.completeError(OfflineDownloadFailed(code, message));
                }
            }
          },
        );
      } on StoreOperationFailed catch (e) {
        _activeDone = null;
        throw OfflineDownloadFailed(e.code, e.message);
      }
      _activeRegionId = regionId;
      if (_cancelRequested) await store.pause(regionId);
      final watchdog = Timer.periodic(_watchdogInterval, (_) {
        final stalled = DateTime.now().difference(lastProgressAt) >= stallAfter;
        if (stalled != current.stalled) {
          current = current.copyWith(stalled: stalled);
          onStatus(current);
        }
      });
      try {
        await done.future;
      } finally {
        watchdog.cancel();
        _activeRegionId = null;
        _activeDone = null;
      }
      final p = await store.progress(regionId);
      completed++;
      bytesDone += p.completedBytes;
      current = current.copyWith(
        completedRegions: completed,
        progress: completed / total,
        downloadedBytes: bytesDone,
        stalled: false,
      );
      onStatus(current);
    }

    final result = await status(bundle, pkg);
    onStatus(result);
    return result;
  }

  /// Stops after pausing the region in progress. Downloaded regions stay.
  Future<void> cancel() async {
    _cancelRequested = true;
    final id = _activeRegionId;
    final done = _activeDone;
    if (done != null && !done.isCompleted) {
      done.completeError(const OfflineDownloadCancelled());
    }
    if (id != null) await store.pause(id);
  }

  /// Deletes every downloaded region of [routeId].
  Future<void> delete(String routeId) async {
    for (final r in await store.listRegions()) {
      if (r.routeId == routeId) await store.delete(r.id);
    }
  }
}
