import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';

/// Bottom navigation shell shared by all protected routes.
class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static int _routeToIndex(String location) {
    if (location.startsWith('/holdings'))  return 1;
    if (location.startsWith('/positions')) return 2;
    if (location.startsWith('/orders'))    return 3;
    if (location.startsWith('/ai'))        return 4;
    if (location.startsWith('/profile'))   return 5;
    return 0; // /dashboard
  }

  static void _onTap(BuildContext context, int index) {
    const routes = ['/dashboard', '/holdings', '/positions', '/orders', '/ai', '/profile'];
    context.go(routes[index]);
  }

  @override
  Widget build(BuildContext context) {
    final location     = GoRouterState.of(context).matchedLocation;
    final currentIndex = _routeToIndex(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          backgroundColor:  AppColors.bg1,
          indicatorColor:   AppColors.accentDim,
          selectedIndex:    currentIndex,
          onDestinationSelected: (i) => _onTap(context, i),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon:         Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label:        'Dashboard',
            ),
            NavigationDestination(
              icon:         Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(Icons.account_balance_wallet),
              label:        'Holdings',
            ),
            NavigationDestination(
              icon:         Icon(Icons.trending_up_outlined),
              selectedIcon: Icon(Icons.trending_up),
              label:        'Positions',
            ),
            NavigationDestination(
              icon:         Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label:        'Orders',
            ),
            NavigationDestination(
              icon:         Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome),
              label:        'AI',
            ),
            NavigationDestination(
              icon:         Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label:        'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
