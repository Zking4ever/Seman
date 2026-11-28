import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/floating_nav_bar.dart';
import '../../../shared/widgets/server_alert_banner.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    NavDestination(
      label: 'Map',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore,
    ),
    NavDestination(
      label: 'Report',
      icon: Icons.shield_outlined,
      activeIcon: Icons.shield,
    ),
    NavDestination(
      label: 'Config',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          navigationShell,
          // Server alert overlay — shown whenever a push/poll alert arrives
          const ServerAlertBanner(),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: FloatingNavBar(
                destinations: _destinations,
                currentIndex: navigationShell.currentIndex,
                onSelected: (index) => navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
