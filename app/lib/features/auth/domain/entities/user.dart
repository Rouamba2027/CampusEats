import 'package:equatable/equatable.dart';

enum UserRole { student, staff, admin }

class User extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final String? identifier;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.identifier,
  });

  @override
  List<Object?> get props => [id, fullName, email, role, identifier];
}
