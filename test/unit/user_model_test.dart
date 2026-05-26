import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1_fellow4u_1/models/user_model.dart';

/// Unit tests for UserModel (requirement 06 - Unit Test).
void main() {
  group('UserModel', () {
    final testJson = {
      'uid': 'test-uid-123',
      'email': 'test@example.com',
      'firstName': 'Nguyen',
      'lastName': 'Van A',
      'role': 'Traveler',
      'country': 'Vietnam',
      'createdAt': '2024-01-15T10:30:00.000',
    };

    test('fromJson tạo đúng đối tượng UserModel', () {
      final user = UserModel.fromJson(testJson);

      expect(user.uid, 'test-uid-123');
      expect(user.email, 'test@example.com');
      expect(user.firstName, 'Nguyen');
      expect(user.lastName, 'Van A');
      expect(user.role, 'Traveler');
      expect(user.country, 'Vietnam');
    });

    test('toJson trả về Map đúng format', () {
      final user = UserModel.fromJson(testJson);
      final json = user.toJson();

      expect(json['uid'], 'test-uid-123');
      expect(json['email'], 'test@example.com');
      expect(json['firstName'], 'Nguyen');
      expect(json['lastName'], 'Van A');
      expect(json['role'], 'Traveler');
      expect(json['country'], 'Vietnam');
      expect(json['createdAt'], isNotNull);
    });

    test('fullName ghép đúng họ tên', () {
      final user = UserModel.fromJson(testJson);
      expect(user.fullName, 'Nguyen Van A');
    });

    test('fromJson xử lý dữ liệu null với giá trị mặc định', () {
      final user = UserModel.fromJson({});

      expect(user.uid, '');
      expect(user.email, '');
      expect(user.firstName, '');
      expect(user.lastName, '');
      expect(user.role, 'Traveler');
      expect(user.country, '');
      expect(user.createdAt, isNotNull);
    });

    test('roundtrip JSON serialization/deserialization', () {
      final original = UserModel.fromJson(testJson);
      final json = original.toJson();
      final restored = UserModel.fromJson(json);

      expect(restored.uid, original.uid);
      expect(restored.email, original.email);
      expect(restored.firstName, original.firstName);
      expect(restored.lastName, original.lastName);
      expect(restored.role, original.role);
      expect(restored.country, original.country);
    });
  });
}
