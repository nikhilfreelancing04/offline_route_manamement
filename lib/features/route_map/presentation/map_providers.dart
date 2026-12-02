import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether native map views are created. Widget tests override this to false
/// because the MapLibre platform view cannot run in the test environment.
final mapRenderingEnabledProvider = Provider<bool>((ref) => true);
