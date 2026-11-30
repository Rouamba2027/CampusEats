import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;
  Future<void> Function()? onBeforeLogout;

  AuthCubit(this.repository) : super(const AuthState());

  Future<void> requestPasswordReset(String email) {
    return repository.requestPasswordReset(email: email);
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return repository.resetPassword(
      email: email,
      code: code,
      newPassword: newPassword,
    );
  }

  Future<void> checkSession() async {
    final user = await repository.getCurrentUser();
    if (user == null) {
      emit(state.copyWith(status: AuthStatus.unauthenticated, clearUser: true));
    } else {
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
        ),
      );
    }
  }

  Future<void> loginStudent(String email, String password) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await repository.loginStudent(
        email: email,
        password: password,
      );
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } on AuthException catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: 'Une erreur est survenue.',
        ),
      );
    }
  }

  Future<void> registerStudent(
    String fullName,
    String email,
    String password,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await repository.registerStudent(
        fullName: fullName,
        email: email,
        password: password,
      );
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } on AuthException catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: 'Une erreur est survenue.',
        ),
      );
    }
  }

  Future<void> loginStaff(String identifier, String password) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await repository.loginStaff(
        identifier: identifier,
        password: password,
      );
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } on AuthException catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, errorMessage: e.message));
    } catch (_) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: 'Une erreur est survenue.',
        ),
      );
    }
  }

  Future<void> logout() async {
    if (onBeforeLogout != null) {
      try {
        await onBeforeLogout!.call();
      } catch (_) {}
    }
    await repository.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  void sessionExpired() {
    if (state.status == AuthStatus.unauthenticated) return;
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }
}
