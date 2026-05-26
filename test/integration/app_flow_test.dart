import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1_fellow4u_1/providers/auth_provider.dart';
import 'package:flutter_application_1_fellow4u_1/providers/tour_provider.dart';
import 'package:flutter_application_1_fellow4u_1/providers/travel_news_provider.dart';
import 'package:flutter_application_1_fellow4u_1/providers/favourite_provider.dart';
import 'package:flutter_application_1_fellow4u_1/config/routes.dart';
import 'package:flutter_application_1_fellow4u_1/screens/onboarding/onboarding_screen.dart';
import '../helpers/firebase_mock.dart';

/// Integration test - full app navigation flow (requirement 06).
void main() {
  setUpAll(() async {
    await initFirebaseForTest();
  });

  Widget createApp() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TourProvider()),
        ChangeNotifierProvider(create: (_) => TravelNewsProvider()),
        ChangeNotifierProvider(create: (_) => FavouriteProvider()),
      ],
      child: MaterialApp(
        onGenerateRoute: AppRoutes.generateRoute,
        home: const OnboardingScreen(),
      ),
    );
  }

  group('App Flow Integration Tests', () {
    testWidgets('onboarding hiển thị trang đầu tiên', (tester) async {
      await tester.pumpWidget(createApp());

      expect(find.text('Tìm hướng dẫn viên địa phương dễ dàng'),
          findsOneWidget);
    });

    testWidgets('onboarding SKIP điều hướng đến login', (tester) async {
      await tester.pumpWidget(createApp());

      await tester.tap(find.text('BỎ QUA'));
      await tester.pumpAndSettle();

      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('onboarding swipe qua các trang', (tester) async {
      await tester.pumpWidget(createApp());

      // Page 1
      expect(find.text('Tìm hướng dẫn viên địa phương dễ dàng'),
          findsOneWidget);

      // Swipe to page 2
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Nhiều tour du lịch khắp thế giới'), findsOneWidget);

      // Swipe to page 3
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();
      expect(find.text('Trải nghiệm du lịch tuyệt vời'), findsOneWidget);
      expect(find.text('Bắt đầu'), findsOneWidget);
    });

    testWidgets('login → forgot password navigation', (tester) async {
      await tester.pumpWidget(createApp());

      // Skip to login
      await tester.tap(find.text('BỎ QUA'));
      await tester.pumpAndSettle();

      // Go to forgot password
      await tester.tap(find.text('Quên mật khẩu?'));
      await tester.pumpAndSettle();

      expect(find.text('Quên mật khẩu'), findsOneWidget);

      // Go back to login via pop
      await tester.tap(find.text('Đăng nhập'));
      await tester.pumpAndSettle();

      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('MultiProvider cung cấp đúng providers', (tester) async {
      await tester.pumpWidget(createApp());

      final element = tester.element(find.byType(OnboardingScreen));
      final authProvider = Provider.of<AuthProvider>(element, listen: false);
      final tourProvider = Provider.of<TourProvider>(element, listen: false);
      final newsProvider =
          Provider.of<TravelNewsProvider>(element, listen: false);
      final favProvider =
          Provider.of<FavouriteProvider>(element, listen: false);

      expect(authProvider, isNotNull);
      expect(tourProvider, isNotNull);
      expect(newsProvider, isNotNull);
      expect(favProvider, isNotNull);
      expect(authProvider.isAuthenticated, false);
    });
  });
}
