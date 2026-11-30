import 'package:campuseats/core/routing/app_router.dart';
import 'package:campuseats/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveAppRedirect', () {
    test('redirects unauthenticated user to login for protected route', () {
      final redirect = resolveAppRedirect(
        status: AuthStatus.unauthenticated,
        role: null,
        location: '/accueil',
      );
      expect(redirect, '/login');
    });

    test('allows unauthenticated user on public route', () {
      final redirect = resolveAppRedirect(
        status: AuthStatus.unauthenticated,
        role: null,
        location: '/login',
      );
      expect(redirect, isNull);
    });

    test('redirects authenticated student away from login', () {
      final redirect = resolveAppRedirect(
        status: AuthStatus.authenticated,
        role: 'student',
        location: '/login',
      );
      expect(redirect, '/accueil');
    });

    test('redirects authenticated staff away from admin', () {
      final redirect = resolveAppRedirect(
        status: AuthStatus.authenticated,
        role: 'staff',
        location: '/admin',
      );
      expect(redirect, '/staff');
    });

    test('redirects authenticated student away from staff', () {
      final redirect = resolveAppRedirect(
        status: AuthStatus.authenticated,
        role: 'student',
        location: '/staff/orders',
      );
      expect(redirect, '/accueil');
    });
  });
}
