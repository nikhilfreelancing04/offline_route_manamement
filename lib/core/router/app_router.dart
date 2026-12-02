import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/offline_maps/presentation/offline_map_screen.dart';
import '../../features/route_details/presentation/route_details_screen.dart';
import '../../features/route_map/presentation/route_map_screen.dart';

GoRouter buildAppRouter() => GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
    GoRoute(
      path: '/route/:routeId',
      builder: (context, state) =>
          RouteDetailsScreen(routeId: state.pathParameters['routeId']!),
    ),
    GoRoute(
      path: '/route/:routeId/map',
      builder: (context, state) =>
          RouteMapScreen(routeId: state.pathParameters['routeId']!),
    ),
    GoRoute(
      path: '/route/:routeId/offline-map',
      builder: (context, state) =>
          OfflineMapScreen(routeId: state.pathParameters['routeId']!),
    ),
  ],
);
