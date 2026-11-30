import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';

class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  static final GlobalKey<ScaffoldState> scaffoldKey =
      GlobalKey<ScaffoldState>();

  static Widget menuButton() {
    return IconButton(
      icon: const Icon(Icons.menu),
      onPressed: () => scaffoldKey.currentState?.openDrawer(),
    );
  }

  static const _items = <_NavItem>[
    _NavItem(
      label: 'Tableau de bord',
      icon: Icons.dashboard_outlined,
      route: '/admin',
    ),
    _NavItem(
      label: 'Publication des menus',
      icon: Icons.restaurant_menu_outlined,
      route: '/admin/menus',
    ),
    _NavItem(
      label: 'Gestion des plats',
      icon: Icons.restaurant_outlined,
      route: '/admin/dishes',
    ),
    _NavItem(
      label: 'Créneaux',
      icon: Icons.schedule_outlined,
      route: '/admin/slots',
    ),
    _NavItem(
      label: 'Utilisateurs',
      icon: Icons.people_outline,
      route: '/admin/users',
    ),
    _NavItem(
      label: 'Statistiques',
      icon: Icons.bar_chart_outlined,
      route: '/admin/stats',
    ),
    _NavItem(
      label: 'Commandes',
      icon: Icons.receipt_long_outlined,
      route: '/admin/orders',
    ),
    _NavItem(
      label: 'Paramètres',
      icon: Icons.settings_outlined,
      route: '/admin/settings',
    ),
    _NavItem(
      label: 'Journal',
      icon: Icons.history_outlined,
      route: '/admin/journal',
    ),
  ];

  int _indexFromLocation(String location) {
    for (var i = _items.length - 1; i >= 0; i--) {
      final route = _items[i].route;
      if (route == '/admin') {
        if (location == '/admin') return i;
      } else if (location.startsWith(route)) {
        return i;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selected = _indexFromLocation(location);
    return Scaffold(
      key: scaffoldKey,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 800) return child;
          return Row(
            children: [
              NavigationRail(
                selectedIndex: _bottomIndex(location),
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: (index) => context.go(
                  const [
                    '/admin',
                    '/admin/menus',
                    '/admin/slots',
                    '/admin/users',
                    '/admin/stats',
                  ][index],
                ),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    label: Text('Tableau'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.restaurant_menu_outlined),
                    label: Text('Menu'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.schedule_outlined),
                    label: Text('Créneaux'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.people_outline),
                    label: Text('Utilisateurs'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.bar_chart_outlined),
                    label: Text('Stats'),
                  ),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: child,
                  ),
                ),
              ),
            ],
          );
        },
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Text(
                  'CampusEats Admin',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    final isSelected = index == selected;
                    return ListTile(
                      leading: Icon(
                        item.icon,
                        color: isSelected
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                      ),
                      title: Text(
                        item.label,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isSelected
                              ? AppColors.primaryDark
                              : AppColors.textPrimary,
                        ),
                      ),
                      selected: isSelected,
                      selectedTileColor: AppColors.primarySoft,
                      onTap: () {
                        Navigator.pop(context);
                        context.go(item.route);
                      },
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: AppColors.textSecondary,
                ),
                title: const Text('Se déconnecter'),
                onTap: () {
                  Navigator.pop(context);
                  context.read<AuthCubit>().logout();
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 800
          ? NavigationBar(
              selectedIndex: _bottomIndex(location),
              onDestinationSelected: (index) {
                const routes = [
                  '/admin',
                  '/admin/menus',
                  '/admin/slots',
                  '/admin/users',
                  '/admin/stats',
                ];
                context.go(routes[index]);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Tableau',
                ),
                NavigationDestination(
                  icon: Icon(Icons.restaurant_menu_outlined),
                  selectedIcon: Icon(Icons.restaurant_menu),
                  label: 'Menu',
                ),
                NavigationDestination(
                  icon: Icon(Icons.schedule_outlined),
                  selectedIcon: Icon(Icons.schedule),
                  label: 'Créneaux',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline),
                  selectedIcon: Icon(Icons.people),
                  label: 'Utilisateurs',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart),
                  label: 'Stats',
                ),
              ],
            )
          : null,
    );
  }

  int _bottomIndex(String location) {
    if (location.startsWith('/admin/menus')) return 1;
    if (location.startsWith('/admin/slots')) return 2;
    if (location.startsWith('/admin/users')) return 3;
    if (location.startsWith('/admin/stats')) return 4;
    return 0;
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final String route;
  const _NavItem({
    required this.label,
    required this.icon,
    required this.route,
  });
}
