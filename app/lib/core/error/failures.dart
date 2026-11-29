import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Erreur serveur. Veuillez réessayer.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Connexion impossible. Vérifiez votre réseau.',
  ]);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Erreur de stockage local.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Identifiants invalides.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Données invalides.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Ressource introuvable.']);
}
