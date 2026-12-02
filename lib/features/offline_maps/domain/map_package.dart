class ZoomBand {
  const ZoomBand({
    required this.minZoom,
    required this.maxZoom,
    required this.bufferMeters,
  });
  final int minZoom;
  final int maxZoom;
  final double bufferMeters;
}

/// How the offline map for a route is packaged (static JSON).
class MapPackage {
  const MapPackage({
    required this.routeId,
    required this.packageVersion,
    required this.styleUrl,
    required this.overview,
    required this.corridor,
    required this.chunkLengthMeters,
    required this.maxTilesPerRegion,
    required this.estimatedBytesPerTile,
    required this.maxParallelRequests,
  });

  final String routeId;

  /// Bump to force re-download after changing the package or style.
  final String packageVersion;
  final String styleUrl;
  final ZoomBand overview;
  final ZoomBand corridor;
  final double chunkLengthMeters;
  final int maxTilesPerRegion;
  final int estimatedBytesPerTile;
  final int maxParallelRequests;
}
