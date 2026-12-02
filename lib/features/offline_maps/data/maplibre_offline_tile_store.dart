import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as ml;

import '../domain/corridor_planner.dart';
import '../domain/offline_tile_store.dart';

/// [OfflineTileStore] backed by MapLibre's offline database on the device.
class MapLibreOfflineTileStore implements OfflineTileStore {
  const MapLibreOfflineTileStore();

  @override
  Future<void> configure({
    required String userAgent,
    required int maxParallelRequests,
    required int tileCountLimit,
  }) async {
    await ml.setHttpHeaders({'User-Agent': userAgent});
    await ml.setOfflineMaxConcurrentRequests(
      maxRequests: maxParallelRequests,
      maxRequestsPerHost: maxParallelRequests,
    );
    await ml.setOfflineTileCountLimit(tileCountLimit);
  }

  @override
  Future<List<StoredRegion>> listRegions() async {
    final regions = await ml.getListOfRegions();
    return [
      for (final r in regions) StoredRegion(id: r.id, metadata: r.metadata),
    ];
  }

  @override
  Future<RegionProgress> progress(int regionId) async {
    final s = await ml.getOfflineRegionStatus(regionId);
    return RegionProgress(
      isComplete: s.isComplete,
      completedResources: s.completedResourceCount,
      requiredResources: s.requiredResourceCount,
      completedBytes: s.completedResourceSize,
    );
  }

  @override
  Future<int> download(
    PlannedRegion region, {
    required String styleUrl,
    required Map<String, dynamic> metadata,
    required void Function(RegionDownloadEvent event) onEvent,
  }) async {
    final b = region.bounds;
    try {
      final created = await ml.downloadOfflineRegion(
        ml.OfflineRegionDefinition(
          bounds: ml.LatLngBounds(
            southwest: ml.LatLng(b.southWest.latitude, b.southWest.longitude),
            northeast: ml.LatLng(b.northEast.latitude, b.northEast.longitude),
          ),
          mapStyleUrl: styleUrl,
          minZoom: region.minZoom.toDouble(),
          maxZoom: region.maxZoom.toDouble(),
        ),
        metadata: metadata,
        onEvent: (event) {
          if (event is ml.InProgress) {
            onEvent(
              RegionDownloadProgress(
                RegionProgress(
                  isComplete: false,
                  completedResources: event.completedResourceCount,
                  requiredResources: event.requiredResourceCount,
                  completedBytes: event.completedResourceSize,
                ),
              ),
            );
          } else if (event is ml.Success) {
            onEvent(const RegionDownloadDone());
          } else if (event is ml.Error) {
            onEvent(
              RegionDownloadFailed(
                event.cause.code,
                event.cause.message ?? event.cause.code,
              ),
            );
          }
        },
      );
      return created.id;
    } on PlatformException catch (e) {
      throw StoreOperationFailed(e.code, e.message ?? e.code);
    }
  }

  @override
  Future<void> pause(int regionId) => ml.pauseOfflineRegionDownload(regionId);

  @override
  Future<void> delete(int regionId) async {
    try {
      await ml.deleteOfflineRegion(regionId);
    } on PlatformException catch (e) {
      if (e.code != 'REGION_NOT_FOUND') rethrow;
    }
  }
}
