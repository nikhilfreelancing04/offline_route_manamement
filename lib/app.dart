import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/journeys/presentation/journey_providers.dart';

class DriverNavigationApp extends ConsumerStatefulWidget {
  const DriverNavigationApp({super.key});

  @override
  ConsumerState<DriverNavigationApp> createState() =>
      _DriverNavigationAppState();
}

class _DriverNavigationAppState extends ConsumerState<DriverNavigationApp> {
  late final GoRouter _router = buildAppRouter();

  @override
  void initState() {
    super.initState();
    _listenToNotificationTaps();
    _pruneOldPositions();
  }

  /// A tapped stop alert opens that route's navigation screen, both while
  /// the app runs and when the tap launched it.
  Future<void> _listenToNotificationTaps() async {
    final notifier = ref.read(stopNotifierProvider);
    try {
      await notifier.initialize(onTap: _open);
      // Ask up front (Android 13+) so stop alerts are never silently lost.
      await notifier.requestPermission();
      final payload = await notifier.launchPayload();
      if (payload != null) _open(payload);
    } on Exception {
      // Notifications unavailable; alerts still show inside the app.
    }
  }

  /// Keeps the breadcrumb log to 30 days so storage does not grow forever.
  Future<void> _pruneOldPositions() async {
    try {
      await ref.read(journeyRepositoryProvider).pruneOldPositions();
    } on Exception {
      // Retried on the next start.
    }
  }

  void _open(String payload) {
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final routeId = data['route_id'] as String?;
      if (routeId != null && mounted) {
        _router.push('/route/$routeId/navigate');
      }
    } on FormatException {
      // Not one of ours.
    }
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Driver Navigation',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
    );
  }
}
