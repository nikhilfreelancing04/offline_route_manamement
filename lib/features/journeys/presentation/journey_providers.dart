import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../proximity_alerts/data/local_stop_notifier.dart';
import '../../proximity_alerts/domain/stop_notifier.dart';
import '../data/journey_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final journeyRepositoryProvider = Provider<JourneyRepository>(
  (ref) => JourneyRepository(ref.watch(appDatabaseProvider)),
);

final stopNotifierProvider = Provider<StopNotifier>(
  (ref) => LocalStopNotifier(),
);
