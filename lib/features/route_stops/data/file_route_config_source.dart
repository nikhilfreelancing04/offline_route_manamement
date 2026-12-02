import 'dart:io';

import 'route_repository.dart';

/// Reads route configuration from a directory on disk. Used by the
/// command-line validator in `tool/` and by tests; the app uses
/// `AssetRouteConfigSource`.
class FileRouteConfigSource implements RouteConfigSource {
  FileRouteConfigSource(this.rootDirectory);

  final String rootDirectory;

  @override
  Future<String?> read(String relativePath) async {
    final file = File('$rootDirectory/$relativePath');
    return await file.exists() ? file.readAsString() : null;
  }
}
