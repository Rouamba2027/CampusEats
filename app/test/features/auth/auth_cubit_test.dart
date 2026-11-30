import 'package:bloc_test/bloc_test.dart';
import 'package:campuseats/core/error/exceptions.dart';
import 'package:campuseats/features/auth/domain/entities/user.dart';
import 'package:campuseats/features/auth/domain/repositories/auth_repository.dart';
import 'package:campuseats/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late AuthCubit cubit;
  const user = User(
    id: 'u1',
    fullName: 'Amina Diallo',
    email: 'amina@campus.edu',
    role: UserRole.student,
  );

  setUp(() {
    repository = MockAuthRepository();
    cubit = AuthCubit(repository);
  });

  tearDown(() => cubit.close());

  test('sessionExpired emits unauthenticated', () {
    cubit.emit(const AuthState(status: AuthStatus.authenticated, user: user));
    cubit.sessionExpired();
    expect(cubit.state.status, AuthStatus.unauthenticated);
  });

  test('logout calls onBeforeLogout and repository.logout', () async {
    var beforeLogoutCalled = false;
    cubit.onBeforeLogout = () async {
      beforeLogoutCalled = true;
    };
    when(() => repository.logout()).thenAnswer((_) async {});

    await cubit.logout();

    expect(beforeLogoutCalled, isTrue);
    verify(() => repository.logout()).called(1);
    expect(cubit.state.status, AuthStatus.unauthenticated);
  });

  blocTest<AuthCubit, AuthState>(
    'loginStudent emits loading then authenticated on success',
    build: () {
      when(() => repository.loginStudent(email: 'a@b.com', password: 'pass'))
          .thenAnswer((_) async => user);
      return AuthCubit(repository);
    },
    act: (cubit) => cubit.loginStudent('a@b.com', 'pass'),
    expect: () => [
      isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
      isA<AuthState>()
          .having((s) => s.status, 'status', AuthStatus.authenticated)
          .having((s) => s.user, 'user', user),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'loginStudent emits loading then failure on AuthException',
    build: () {
      when(() => repository.loginStudent(email: 'a@b.com', password: 'bad'))
          .thenThrow(const AuthException(message: 'Identifiants invalides.'));
      return AuthCubit(repository);
    },
    act: (cubit) => cubit.loginStudent('a@b.com', 'bad'),
    expect: () => [
      isA<AuthState>().having((s) => s.status, 'status', AuthStatus.loading),
      isA<AuthState>()
          .having((s) => s.status, 'status', AuthStatus.failure)
          .having((s) => s.errorMessage, 'error', 'Identifiants invalides.'),
    ],
  );
}
