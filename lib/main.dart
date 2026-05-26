import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'config/firebase_options.dart';
import 'config/routes.dart';
import 'providers/auth_provider.dart';
import 'providers/tour_provider.dart';
import 'providers/travel_news_provider.dart';
import 'providers/favourite_provider.dart';

/// App entry point.
/// Initializes Firebase (requirement 05) and sets up
/// MultiProvider for state management (requirement 02).
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const Fellow4UApp());
}

class Fellow4UApp extends StatelessWidget {
  const Fellow4UApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider wraps entire app (requirement 02 - Provider + MultiProvider)
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TourProvider()),
        ChangeNotifierProvider(create: (_) => TravelNewsProvider()),
        ChangeNotifierProvider(create: (_) => FavouriteProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Fellow4U',
            theme: ThemeData(
              primarySwatch: Colors.teal,
              useMaterial3: true,
            ),
            // Named routes with route generator (requirement 04)
            onGenerateRoute: AppRoutes.generateRoute,
            // Redirect based on auth state
            initialRoute: authProvider.isAuthenticated
                ? AppRoutes.home
                : AppRoutes.onboarding,
          );
        },
      ),
    );
  }
}
