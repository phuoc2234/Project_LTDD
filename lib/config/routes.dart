import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/main_screen.dart';
import '../screens/device/camera_screen.dart';
import '../screens/device/sensor_screen.dart';
import '../screens/device/location_screen.dart';
import '../screens/admin/admin_home_screen.dart';
import '../screens/guide/trip_information_screen.dart';
import '../screens/tour/tour_detail_screen.dart';

/// Centralized route names & generator for the entire app.
/// Demonstrates Navigator with named routes, arguments passing,
/// push, pop, popUntil patterns (requirement 04).
class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String admin = '/admin';
  static const String camera = '/device/camera';
  static const String sensor = '/device/sensor';
  static const String location = '/device/location';
  /// Guide flow: trip form + add attractions (see [TripInformationScreen]).
  static const String tripInformation = '/guide/trip-information';
  static const String tourDetail = '/tour/detail';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const MainScreen());
      case admin:
        return MaterialPageRoute(builder: (_) => const AdminHomeScreen());
      case camera:
        return MaterialPageRoute(builder: (_) => const CameraScreen());
      case sensor:
        return MaterialPageRoute(builder: (_) => const SensorScreen());
      case location:
        return MaterialPageRoute(builder: (_) => const LocationScreen());
      case tripInformation:
        final args = settings.arguments;
        String guide = '';
        String city = 'Danang';
        if (args is Map<String, dynamic>) {
          guide = args['guideName'] as String? ?? '';
          city = args['initialCity'] as String? ?? 'Danang';
        }
        return MaterialPageRoute(
          builder: (_) => TripInformationScreen(
            guideName: guide,
            initialCity: city,
          ),
        );
      case tourDetail:
        return MaterialPageRoute(
          builder: (_) => const TourDetailScreen(data: TourDetailScreen.figmaSample),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Không tìm thấy trang: ${settings.name}')),
          ),
        );
    }
  }
}
