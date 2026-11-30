import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/auth/presentation/pages/landing_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/profile_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/staff_login_page.dart';
import '../../features/cart_and_slots/data/datasources/time_slot_remote_datasource.dart';
import '../../features/cart_and_slots/presentation/pages/cart_page.dart';
import '../../features/cart_and_slots/presentation/pages/order_confirmation_page.dart';
import '../../features/cart_and_slots/presentation/pages/slot_selection_page.dart';
import '../../features/menu/domain/repositories/menu_repository.dart';
import '../../features/menu/presentation/pages/dish_detail_page.dart';
import '../../features/menu/presentation/pages/home_page.dart';
import '../../features/menu/presentation/pages/menu_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/orders/presentation/pages/history_page.dart';
import '../../features/orders/presentation/pages/order_tracking_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/staff/presentation/pages/admin_dashboard_page.dart';
import '../../features/staff/presentation/pages/admin_journal_page.dart';
import '../../features/staff/presentation/pages/admin_menus_page.dart';
import '../../features/staff/presentation/pages/admin_menu_publication_page.dart';
import '../../features/staff/presentation/pages/admin_orders_page.dart';
import '../../features/staff/presentation/pages/admin_settings_page.dart';
import '../../features/staff/presentation/pages/admin_shell.dart';
import '../../features/staff/presentation/pages/admin_slots_page.dart';
import '../../features/staff/presentation/pages/admin_stats_page.dart';
import '../../features/staff/presentation/pages/admin_user_detail_page.dart';
import '../../features/staff/presentation/pages/admin_users_page.dart';
import '../../features/staff/presentation/pages/staff_dashboard_page.dart';
import '../../features/staff/presentation/pages/staff_order_detail_page.dart';
import '../../features/staff/presentation/pages/staff_orders_page.dart';
import '../../features/staff/presentation/pages/staff_profile_page.dart';
import '../../features/staff/presentation/pages/staff_shell.dart';
import '../../features/staff/presentation/pages/staff_slots_page.dart';

class StudentShell extends StatelessWidget {
  final Widget child;
  const StudentShell({super.key, required this.child});

  int _indexFromLocation(String location) {
    if (location.startsWith('/profile')) return 4;
    if (location.startsWith('/history')) return 3;
    if (location.startsWith('/orders')) return 2;
    if (location.startsWith('/menu')) return 1;
    return 0; // /accueil
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexFromLocation(location);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 800) return child;
          return Row(
            children: [
              NavigationRail(
                selectedIndex: index,
                labelType: NavigationRailLabelType.all,
                onDestinationSelected: (i) => context.go(
                  const [
                    '/accueil',
                    '/menu',
                    '/orders',
                    '/history',
                    '/profile',
                  ][i],
                ),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.home_outlined),
                    label: Text('Accueil'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.restaurant_menu_outlined),
                    label: Text('Menu'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.shopping_bag_outlined),
                    label: Text('Commandes'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.history_outlined),
                    label: Text('Historique'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.person_outline),
                    label: Text('Profil'),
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
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 800
          ? NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (i) {
                switch (i) {
                  case 0:
                    context.go('/accueil');
                    break;
                  case 1:
                    context.go('/menu');
                    break;
                  case 2:
                    context.go('/orders');
                    break;
                  case 3:
                    context.go('/history');
                    break;
                  case 4:
                    context.go('/profile');
                    break;
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Accueil',
                ),
                NavigationDestination(
                  icon: Icon(Icons.restaurant_menu_outlined),
                  selectedIcon: Icon(Icons.restaurant_menu),
                  label: 'Menu',
                ),
                NavigationDestination(
                  icon: Icon(Icons.shopping_bag_outlined),
                  selectedIcon: Icon(Icons.shopping_bag),
                  label: 'Commandes',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_outlined),
                  selectedIcon: Icon(Icons.history),
                  label: 'Historique',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            )
          : null,
    );
  }
}

String? resolveAppRedirect({
  required AuthStatus status,
  required String? role,
  required String location,
}) {
  final loggedIn = status == AuthStatus.authenticated;
  final publicRoutes = [
    '/',
    '/login',
    '/forgot-password',
    '/register',
    '/staff-login',
  ].contains(location);

  if (!loggedIn && !publicRoutes) return '/login';
  if (loggedIn) {
    if (publicRoutes) {
      if (role == 'staff') return '/staff';
      if (role == 'admin') return '/admin';
      return '/accueil';
    }

    if (location.startsWith('/admin') && role != 'admin') {
      return role == 'staff' ? '/staff' : '/accueil';
    }
    if (location.startsWith('/staff') && role != 'staff' && role != 'admin') {
      return '/accueil';
    }
  }
  return null;
}

GoRouter createRouter({
  required AuthCubit authCubit,
  required MenuRepository menuRepository,
  required TimeSlotRemoteDataSource timeSlotRemoteDataSource,
}) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefresh(authCubit),
    redirect: (context, state) => resolveAppRedirect(
      status: authCubit.state.status,
      role: authCubit.state.user?.role.name,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: '/', builder: (context, state) => const LandingPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => ForgotPasswordPage(
          initialEmail: state.extra as String? ?? '',
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/staff-login',
        builder: (context, state) => const StaffLoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => StudentShell(child: child),
        routes: [
          GoRoute(
            path: '/accueil',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/menu',
            builder: (context, state) => const MenuPage(),
            routes: [
              GoRoute(
                path: 'dish/:id',
                builder: (context, state) => DishDetailPage(
                  dishId: state.pathParameters['id']!,
                  menuRepository: menuRepository,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/orders',
            builder: (context, state) => const OrdersPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) =>
                    OrderTrackingPage(orderId: state.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
      GoRoute(path: '/cart', builder: (context, state) => const CartPage()),
      GoRoute(
        path: '/slots',
        builder: (context, state) => const SlotSelectionPage(),
      ),
      GoRoute(
        path: '/order-confirmation',
        builder: (context, state) => const OrderConfirmationPage(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => StaffShell(child: child),
        routes: [
          GoRoute(
            path: '/staff',
            builder: (context, state) => const StaffDashboardPage(),
            routes: [
              GoRoute(
                path: 'slots',
                builder: (context, state) => StaffSlotsPage(
                  timeSlotRemoteDataSource: timeSlotRemoteDataSource,
                ),
              ),
              GoRoute(
                path: 'profile',
                builder: (context, state) => const StaffProfilePage(),
              ),
              GoRoute(
                path: 'orders',
                builder: (context, state) => const StaffOrdersPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => StaffOrderDetailPage(
                      orderId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/admin',
            builder: (context, state) => const AdminDashboardPage(),
            routes: [
              GoRoute(
                path: 'menus',
                builder: (context, state) => const AdminMenuPublicationPage(),
              ),
              GoRoute(
                path: 'dishes',
                builder: (context, state) => const AdminMenusPage(),
              ),
              GoRoute(
                path: 'slots',
                builder: (context, state) => const AdminSlotsPage(),
              ),
              GoRoute(
                path: 'users',
                builder: (context, state) => const AdminUsersPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => AdminUserDetailPage(
                      userId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'stats',
                builder: (context, state) => const AdminStatsPage(),
              ),
              GoRoute(
                path: 'orders',
                builder: (context, state) => const AdminOrdersPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => StaffOrderDetailPage(
                      orderId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'settings',
                builder: (context, state) => const AdminSettingsPage(),
              ),
              GoRoute(
                path: 'journal',
                builder: (context, state) => const AdminJournalPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class GoRouterRefresh extends ChangeNotifier {
  GoRouterRefresh(AuthCubit cubit) {
    cubit.stream.listen((_) => notifyListeners());
  }
}
