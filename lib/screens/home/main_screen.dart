import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/tour_provider.dart';
import '../../providers/travel_news_provider.dart';
import '../../widgets/bottom_nav_bar.dart';

// Tab content imports (reuse existing pages)
import '../../home.dart';
import '../../search.dart';
import '../../mytrips/mytrip.dart';
import '../../chat/chat_mess.dart';
import '../../favourite/Favourite.dart';
import 'profile_tab.dart';

/// Main screen with shared BottomNavigationBar.
/// Uses IndexedStack to preserve tab state (requirement 02 - state management).
/// Central navigation hub (requirement 04).
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const _HomeTab(),
    SearchPage(),
    CurrentTripsPage(),
    NotificationPage(),
    FavouritePage(),
    const ProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    // Load API data on startup via Providers (requirement 01 + 02)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TourProvider>().loadTours();
      context.read<TravelNewsProvider>().loadNews();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: _tabs,
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

/// Home tab wrapper that uses Provider data.
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return ExplorePage();
  }
}
