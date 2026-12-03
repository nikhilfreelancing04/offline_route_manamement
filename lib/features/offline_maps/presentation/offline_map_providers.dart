import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/offline_storage/device_storage.dart';
import '../../route_stops/presentation/route_providers.dart';
import '../data/map_package_repository.dart';
import '../data/maplibre_offline_tile_store.dart';
import '../domain/offline_map_service.dart';
import '../domain/offline_tile_store.dart';

final offlineTileStoreProvider = Provider<OfflineTileStore>(
  (ref) => const MapLibreOfflineTileStore(),
);

final deviceStorageProvider = Provider<DeviceStorage>(
  (ref) => const PlatformDeviceStorage(),
);

final offlineMapServiceProvider = Provider<OfflineMapService>(
  (ref) => OfflineMapService(
    store: ref.watch(offlineTileStoreProvider),
    storage: ref.watch(deviceStorageProvider),
  ),
);

final mapPackageRepositoryProvider = Provider<MapPackageRepository>(
  (ref) => MapPackageRepository(ref.watch(combinedRouteSourceProvider)),
);

/// The map package of a route, by route id.
final mapPackageProvider = FutureProvider.family<MapPackageLoad, String>((
  ref,
  routeId,
) async {
  final bundle = await ref.watch(routeByIdProvider(routeId).future);
  if (bundle == null) return const MapPackageLoad(null, []);
  return ref.watch(mapPackageRepositoryProvider).load(bundle.definition);
});

/// Offline map status of a route, with download, cancel and delete actions.
/// Kept alive so a download continues while the driver leaves the screen.
final offlineMapControllerProvider =
    AsyncNotifierProvider.family<
      OfflineMapController,
      OfflineMapStatus,
      String
    >(OfflineMapController.new);

class OfflineMapController extends AsyncNotifier<OfflineMapStatus> {
  OfflineMapController(this.routeId);

  final String routeId;
  bool _busy = false;

  OfflineMapService get _service => ref.read(offlineMapServiceProvider);

  @override
  Future<OfflineMapStatus> build() async {
    final bundle = await ref.watch(routeByIdProvider(routeId).future);
    final pkg = await ref.watch(mapPackageProvider(routeId).future);
    if (bundle == null) {
      return const OfflineMapStatus(
        state: OfflineMapState.unavailable,
        message: 'Route not found.',
      );
    }
    if (pkg.hasErrors) {
      return OfflineMapStatus(
        state: OfflineMapState.unavailable,
        message: 'Map package has errors: ${pkg.issues.first.message}',
      );
    }
    try {
      return await _service.status(bundle, pkg.package);
    } on Exception catch (e) {
      return OfflineMapStatus(
        state: OfflineMapState.failed,
        message: 'Could not read the offline map database ($e).',
      );
    }
  }

  bool get isBusy => _busy;

  Future<void> download() async {
    if (_busy) return;
    final bundle = await ref.read(routeByIdProvider(routeId).future);
    final pkg = (await ref.read(mapPackageProvider(routeId).future)).package;
    if (bundle == null || pkg == null) return;
    _busy = true;
    try {
      await _service.download(
        bundle,
        pkg,
        onStatus: (s) {
          if (ref.mounted) state = AsyncData(s);
        },
      );
    } on InsufficientStorageException catch (e) {
      _fail(
        'Not enough free storage. Needs about ${_mb(e.requiredBytes)}, '
        '${_mb(e.freeBytes)} free.',
      );
    } on OfflineDownloadCancelled {
      await _refresh();
    } on OfflineDownloadFailed catch (e) {
      _fail(e.friendlyMessage);
    } on Exception catch (e) {
      _fail('Download failed ($e). Try again; downloaded parts are kept.');
    } finally {
      _busy = false;
    }
  }

  Future<void> cancel() => _service.cancel();

  Future<void> deleteDownload() async {
    if (_busy) await _service.cancel();
    await _service.delete(routeId);
    await _refresh();
  }

  Future<void> _refresh() async {
    if (!ref.mounted) return;
    state = await AsyncValue.guard(build);
  }

  void _fail(String message) {
    if (!ref.mounted) return;
    final prev = state.value;
    state = AsyncData(
      OfflineMapStatus(
        state: OfflineMapState.failed,
        plan: prev?.plan,
        completedRegions: prev?.completedRegions ?? 0,
        progress: prev?.progress ?? 0,
        downloadedBytes: prev?.downloadedBytes ?? 0,
        message: message,
      ),
    );
  }

  static String _mb(int bytes) => '${(bytes / (1024 * 1024)).ceil()} MB';
}
