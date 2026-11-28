import 'package:go_router/go_router.dart';

import '../features/config/presentation/config_screen.dart';
import '../features/map/presentation/map_screen.dart';
import '../features/report/presentation/report_screen.dart';
import '../features/shell/presentation/app_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/map',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/map',
              builder: (context, state) => const MapScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/report',
              builder: (context, state) => const ReportScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/config',
              builder: (context, state) => const ConfigScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
