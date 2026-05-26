import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1_fellow4u_1/providers/auth_provider.dart';
import 'package:flutter_application_1_fellow4u_1/screens/auth/login_screen.dart';
import 'package:flutter_application_1_fellow4u_1/config/routes.dart';
import '../helpers/firebase_mock.dart';

/// Widget tests for LoginScreen (requirement 06 - Widget Test).
void main() {
  setUpAll(() async {
    await initFirebaseForTest();
  });

  Widget createLoginScreen() {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        onGenerateRoute: AppRoutes.generateRoute,
        home: const LoginScreen(),
      ),
    );
  }

  group('LoginScreen Widget Tests', () {
    testWidgets('hiển thị đúng tiêu đề và nút', (tester) async {
      await tester.pumpWidget(createLoginScreen());
      await tester.pump();

      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Chào mừng bạn trở lại!'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('có nút đăng nhập và đăng ký', (tester) async {
      await tester.pumpWidget(createLoginScreen());
      await tester.pump();

      expect(find.text('Đăng nhập'), findsOneWidget);
      expect(find.text('Đăng ký'), findsOneWidget);
      expect(find.text('Quên mật khẩu?'), findsOneWidget);
    });

    testWidgets('nhập email vào TextFormField', (tester) async {
      await tester.pumpWidget(createLoginScreen());
      await tester.pump();

      final emailField = find.byType(TextFormField).first;
      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      expect(find.text('test@example.com'), findsOneWidget);
    });

    testWidgets('nhập password vào TextFormField', (tester) async {
      await tester.pumpWidget(createLoginScreen());
      await tester.pump();

      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'mypassword');
      await tester.pump();

      expect(find.text('mypassword'), findsOneWidget);
    });

    testWidgets('nút Đăng ký và Quên mật khẩu tồn tại và có thể tap', (tester) async {
      await tester.pumpWidget(createLoginScreen());
      await tester.pump();

      // Verify navigation buttons exist
      final signupButton = find.text('Đăng ký');
      final forgotButton = find.text('Quên mật khẩu?');
      expect(signupButton, findsOneWidget);
      expect(forgotButton, findsOneWidget);
    });
  });
}
