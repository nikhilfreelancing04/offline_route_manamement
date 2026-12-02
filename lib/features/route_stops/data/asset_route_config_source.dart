import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'route_repository.dart';

/// Reads route configuration bundled under `assets/data/`.
class AssetRouteConfigSource implements RouteConfigSource {
  AssetRouteConfigSource({AssetBundle? bundle, this.root = 'assets/data'})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String root;

  @override
  Future<String?> read(String relativePath) async {
    try {
      return await _bundle.loadString('$root/$relativePath', cache: false);
    } on FlutterError {
      // Asset not bundled: e.g. route geometry not supplied yet.
      return null;
    }
  }
}
