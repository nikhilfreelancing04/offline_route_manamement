import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/route_details/presentation/route_details_screen.dart';

GoRouter buildAppRouter() => GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
    GoRoute(
      path: '/route/:routeId',
      builder: (context, state) =>
          RouteDetailsScreen(routeId: state.pathParameters['routeId']!),
    ),
  ],
);
