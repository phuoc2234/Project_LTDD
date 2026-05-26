import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1_fellow4u_1/providers/auth_provider.dart';
import 'package:flutter_application_1_fellow4u_1/screens/auth/signup_screen.dart';
import 'package:flutter_application_1_fellow4u_1/config/routes.dart';
import '../helpers/firebase_mock.dart';

/// Widget tests for SignupScreen (requirement 06 - Widget Test).
void main() {
  setUpAll(() async {
    await initFirebaseForTest();
  });

  Widget createSignupScreen() {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        onGenerateRoute: AppRoutes.generateRoute,
        home: const SignupScreen(),
      ),
    );
  }

  group('SignupScreen Widget Tests', () {
    testWidgets('hiển thị đúng tiêu đề', (tester) async {
      await tester.pumpWidget(createSignupScreen());
      await tester.pump();

      expect(find.text('Sign Up'), findsOneWidget);
    });

    testWidgets('hiển thị radio button Traveler và Guide', (tester) async {
      await tester.pumpWidget(createSignupScreen());
      await tester.pump();

      expect(find.text('Traveler'), findsOneWidget);
      expect(find.text('Guide'), findsOneWidget);
    });

    testWidgets('hiển thị các trường nhập liệu', (tester) async {
      await tester.pumpWidget(createSignupScreen());
      await tester.pump();

      // Has multiple TextFormFields
      expect(find.byType(TextFormField), findsWidgets);
    });

    testWidgets('nhập tên vào form', (tester) async {
      await tester.pumpWidget(createSignupScreen());
      await tester.pump();

      final firstField = find.byType(TextFormField).first;
      await tester.enterText(firstField, 'Nguyen');
      await tester.pump();

      expect(find.text('Nguyen'), findsOneWidget);
    });
  });
}
