import 'package:flutter_test/flutter_test.dart';
import 'package:campuseats/features/auth/data/models/user_model.dart';
import 'package:campuseats/features/auth/domain/entities/user.dart';

void main() {
  group('UserModel', () {
    test('fromJson parses MongoDB backend user with firstName/lastName', () {
      final json = {
        '_id': '67471234567890abcdef1234',
        'firstName': 'Amina',
        'lastName': 'Diallo',
        'email': 'amina@campus.edu',
        'role': 'student',
      };

      final user = UserModel.fromJson(json);

      expect(user.id, '67471234567890abcdef1234');
      expect(user.fullName, 'Amina Diallo');
      expect(user.email, 'amina@campus.edu');
      expect(user.role, UserRole.student);
    });

    test('fromJson parses staff user with identifier', () {
      final json = {
        '_id': 'staff_id',
        'fullName': 'M. Koné',
        'email': 'kone@campus.edu',
        'identifier': 'STAFF001',
        'role': 'staff',
      };

      final user = UserModel.fromJson(json);

      expect(user.id, 'staff_id');
      expect(user.fullName, 'M. Koné');
      expect(user.identifier, 'STAFF001');
      expect(user.role, UserRole.staff);
    });
  });
}
