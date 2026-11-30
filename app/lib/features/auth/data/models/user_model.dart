import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.role,
    super.identifier,
    super.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['_id'] ?? '').toString();
    final firstName = json['firstName'] as String?;
    final lastName = json['lastName'] as String?;
    String fullName = json['fullName'] as String? ?? '';
    if (fullName.isEmpty && (firstName != null || lastName != null)) {
      fullName = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    }
    if (fullName.isEmpty) {
      fullName = json['email'] as String? ?? '';
    }

    final roleStr = json['role'] as String?;
    final role = UserRole.values.firstWhere(
      (r) => r.name == roleStr,
      orElse: () => UserRole.student,
    );

    return UserModel(
      id: id,
      fullName: fullName,
      email: json['email'] as String? ?? '',
      role: role,
      identifier: json['identifier'] as String?,
      isActive: json['is_active'] as bool? ?? json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'role': role.name,
      'identifier': identifier,
      'is_active': isActive,
    };
  }
}
