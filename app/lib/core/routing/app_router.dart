import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/staff_login_page.dart';
import '../../features/cart_and_slots/presentation/pages/cart_page.dart';
import '../../features/cart_and_slots/presentation/pages/order_confirmation_page.dart';
import '../../features/cart_and_slots/presentation/pages/slot_selection_page.dart';
import '../../features/menu/domain/repositories/menu_repository.dart';
import '../../features/menu/presentation/pages/dish_detail_page.dart';
import '../../features/menu/presentation/pages/menu_page.dart';
import '../../features/orders/presentation/pages/order_tracking_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/staff/presentation/pages/admin_page.dart';
import '../../features/staff/presentation/pages/staff_dashboard_page.dart';

class StudentShell extends StatelessWidget {
  final Widget child;
  const StudentShell({super.key, required this.child});

  int _indexFromLocation(String location) {
    if (location.startsWith('/orders')) return 2;
    if (location.startsWith('/cart')) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexFromLocation(location);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) {
          switch (i) {
            case 0:
              context.go('/menu');
              break;
            case 1:
              context.go('/cart');
              break;
            case 2:
              context.go('/orders');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart),
            label: 'Panier',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Commandes',
          ),
        ],
      ),
    );
  }
}

GoRouter createRouter({
  required AuthCubit authCubit,
  required MenuRepository menuRepository,
}) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefresh(authCubit),
    redirect: (context, state) {
      final auth = authCubit.state;
      final loggedIn = auth.status == AuthStatus.authenticated;
      final location = state.matchedLocation;
      final loggingIn = [
        '/login',
        '/register',
        '/staff-login',
      ].contains(location);

      if (!loggedIn && !loggingIn) return '/login';
      if (loggedIn) {
        final role = auth.user?.role.name;
        if (loggingIn) {
          if (role == 'staff') return '/staff';
          if (role == 'admin') return '/admin';
          return '/menu';
        }

        // Garde d'accès par rôle
        if (location.startsWith('/admin') && role != 'admin') {
          return role == 'staff' ? '/staff' : '/menu';
        }
        if (location.startsWith('/staff') &&
            role != 'staff' &&
            role != 'admin') {
          return '/menu';
        }
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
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
          GoRoute(path: '/cart', builder: (context, state) => const CartPage()),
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
        ],
      ),
      GoRoute(
        path: '/slots',
        builder: (context, state) => const SlotSelectionPage(),
      ),
      GoRoute(
        path: '/order-confirmation',
        builder: (context, state) => const OrderConfirmationPage(),
      ),
      GoRoute(
        path: '/staff',
        builder: (context, state) => const StaffDashboardPage(),
      ),
      GoRoute(path: '/admin', builder: (context, state) => const AdminPage()),
    ],
  );
}

class GoRouterRefresh extends ChangeNotifier {
  GoRouterRefresh(AuthCubit cubit) {
    cubit.stream.listen((_) => notifyListeners());
  }
}
