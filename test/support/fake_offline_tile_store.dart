import 'dart:async';

import 'package:driver_navigation_app/core/offline_storage/device_storage.dart';
import 'package:driver_navigation_app/features/offline_maps/domain/corridor_planner.dart';
import 'package:driver_navigation_app/features/offline_maps/domain/offline_tile_store.dart';

/// In-memory tile store. Downloads finish on the next microtask unless
/// [failKeys], [stallKeys] or [holdDownloads] say otherwise.
class FakeOfflineTileStore implements OfflineTileStore {
  final Map<int, StoredRegion> regions = {};
  final Map<int, RegionProgress> progressById = {};
  final List<String> downloadedKeys = [];
  final List<int> deleted = [];
  final List<int> paused = [];
  final Set<String> failKeys = {};
  final Set<String> stallKeys = {};
  ({String userAgent, int parallel, int limit})? configured;
  int _nextId = 1;

  static const int bytesPerRegion = 1000;

  /// Adds a region as if downloaded in an earlier app session.
  int seed(Map<String, dynamic> metadata, {bool complete = true}) {
    final id = _nextId++;
    regions[id] = StoredRegion(id: id, metadata: metadata);
    progressById[id] = RegionProgress(
      isComplete: complete,
      completedResources: complete ? 10 : 4,
      requiredResources: 10,
      completedBytes: complete ? bytesPerRegion : 400,
    );
    return id;
  }

  @override
  Future<void> configure({
    required String userAgent,
    required int maxParallelRequests,
    required int tileCountLimit,
  }) async {
    configured = (
      userAgent: userAgent,
      parallel: maxParallelRequests,
      limit: tileCountLimit,
    );
  }

  @override
  Future<List<StoredRegion>> listRegions() async => regions.values.toList();

  @override
  Future<RegionProgress> progress(int regionId) async =>
      progressById[regionId]!;

  @override
  Future<int> download(
    PlannedRegion region, {
    required String styleUrl,
    required Map<String, dynamic> metadata,
    required void Function(RegionDownloadEvent event) onEvent,
  }) async {
    final id = _nextId++;
    regions[id] = StoredRegion(id: id, metadata: metadata);
    progressById[id] = const RegionProgress(
      isComplete: false,
      completedResources: 0,
      requiredResources: 10,
      completedBytes: 0,
    );
    downloadedKeys.add(region.key);
    if (stallKeys.contains(region.key)) return id;
    scheduleMicrotask(() {
      if (failKeys.contains(region.key)) {
        onEvent(
          const RegionDownloadFailed('NETWORK', 'Unable to resolve host'),
        );
        return;
      }
      const half = RegionProgress(
        isComplete: false,
        completedResources: 5,
        requiredResources: 10,
        completedBytes: bytesPerRegion ~/ 2,
      );
      progressById[id] = half;
      onEvent(const RegionDownloadProgress(half));
      progressById[id] = const RegionProgress(
        isComplete: true,
        completedResources: 10,
        requiredResources: 10,
        completedBytes: bytesPerRegion,
      );
      onEvent(const RegionDownloadDone());
    });
    return id;
  }

  @override
  Future<void> pause(int regionId) async => paused.add(regionId);

  @override
  Future<void> delete(int regionId) async {
    deleted.add(regionId);
    regions.remove(regionId);
    progressById.remove(regionId);
  }
}

class FakeDeviceStorage implements DeviceStorage {
  FakeDeviceStorage([this.free]);
  int? free;

  @override
  Future<int?> freeBytes() async => free;
}
