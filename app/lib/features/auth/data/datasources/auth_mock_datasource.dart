import '../../../../core/error/exceptions.dart';
import '../../domain/entities/user.dart';
import '../models/user_model.dart';

class AuthMockDataSource {
  UserModel? _currentUser;

  final List<Map<String, String>> _students = [
    {
      'id': 'stu-1',
      'fullName': 'Amina Diallo',
      'email': 'amina@campus.edu',
      'password': 'password123',
    },
  ];

  final List<Map<String, String>> _staff = [
    {
      'id': 'staff-1',
      'fullName': 'M. Koné',
      'email': 'kone@campus.edu',
      'identifier': 'STAFF001',
      'password': 'staff123',
      'role': 'staff',
    },
    {
      'id': 'admin-1',
      'fullName': 'Mme Traoré',
      'email': 'admin@campus.edu',
      'identifier': 'ADMIN001',
      'password': 'admin123',
      'role': 'admin',
    },
  ];

  Future<UserModel> loginStudent({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final match = _students.where((s) => s['email'] == email && s['password'] == password);
    if (match.isEmpty) {
      throw const AuthException(message: 'Email ou mot de passe incorrect.');
    }
    final s = match.first;
    _currentUser = UserModel(id: s['id']!, fullName: s['fullName']!, email: s['email']!, role: UserRole.student);
    return _currentUser!;
  }

  Future<UserModel> registerStudent({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final exists = _students.any((s) => s['email'] == email);
    if (exists) {
      throw const AuthException(message: 'Cette adresse e-mail est déjà utilisée.');
    }
    final id = 'stu-${_students.length + 1}';
    _students.add({'id': id, 'fullName': fullName, 'email': email, 'password': password});
    _currentUser = UserModel(id: id, fullName: fullName, email: email, role: UserRole.student);
    return _currentUser!;
  }

  Future<UserModel> loginStaff({required String identifier, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final match = _staff.where((s) => s['identifier'] == identifier && s['password'] == password);
    if (match.isEmpty) {
      throw const AuthException(message: 'Identifiant ou mot de passe incorrect.');
    }
    final s = match.first;
    final role = s['role'] == 'admin' ? UserRole.admin : UserRole.staff;
    _currentUser = UserModel(
      id: s['id']!,
      fullName: s['fullName']!,
      email: s['email']!,
      role: role,
      identifier: s['identifier'],
    );
    return _currentUser!;
  }

  Future<UserModel?> getCurrentUser() async => _currentUser;

  void restoreSession(User user) {
    _currentUser = UserModel(
      id: user.id,
      fullName: user.fullName,
      email: user.email,
      role: user.role,
      identifier: user.identifier,
    );
  }

  Future<void> logout() async {
    _currentUser = null;
  }
}
