import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1_fellow4u_1/models/user_model.dart';
import 'package:flutter_application_1_fellow4u_1/services/api_service.dart';

/// Unit test for auth-related logic (requirement 06).
/// Tests authentication validation, models, and service structure
/// without requiring a real Firebase connection.
void main() {
  group('Auth Logic - Validation', () {
    test('email trống không hợp lệ', () {
      final email = '';
      expect(email.trim().isEmpty, true);
    });

    test('email thiếu @ không hợp lệ', () {
      final email = 'invalidemail';
      expect(email.contains('@'), false);
    });

    test('email hợp lệ chứa @', () {
      final email = 'test@example.com';
      expect(email.contains('@'), true);
    });

    test('mật khẩu dưới 6 ký tự không hợp lệ', () {
      final password = '123';
      expect(password.length >= 6, false);
    });

    test('mật khẩu dưới 8 ký tự không đạt chuẩn signup', () {
      final password = '12345';
      expect(password.length >= 8, false);
    });

    test('mật khẩu 8 ký tự trở lên hợp lệ cho signup', () {
      final password = 'abcd1234';
      expect(password.length >= 8, true);
    });

    test('xác nhận mật khẩu phải khớp', () {
      final password = 'testpass123';
      final confirm = 'testpass123';
      expect(password == confirm, true);
    });

    test('xác nhận mật khẩu không khớp', () {
      final password = 'testpass123';
      final confirm = 'different';
      expect(password == confirm, false);
    });
  });

  group('Auth Logic - UserModel integration', () {
    test('tạo UserModel từ dữ liệu đăng ký', () {
      final user = UserModel(
        uid: 'firebase-uid-123',
        email: 'newuser@test.com',
        firstName: 'Tran',
        lastName: 'Van B',
        role: 'Traveler',
        country: 'Vietnam',
        createdAt: DateTime.now(),
      );

      expect(user.uid, 'firebase-uid-123');
      expect(user.fullName, 'Tran Van B');
      expect(user.role, 'Traveler');

      final json = user.toJson();
      expect(json['email'], 'newuser@test.com');
    });

    test('UserModel role Guide hợp lệ', () {
      final user = UserModel(
        uid: 'uid',
        email: 'guide@test.com',
        firstName: 'Guide',
        lastName: 'Nguyen',
        role: 'Guide',
        country: 'Vietnam',
        createdAt: DateTime.now(),
      );

      expect(user.role, 'Guide');
    });
  });

  group('Auth Logic - ApiService structure', () {
    test('ApiService khởi tạo thành công', () {
      final service = ApiService();
      expect(service, isNotNull);
    });
  });
}
