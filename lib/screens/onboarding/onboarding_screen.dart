import 'package:flutter/material.dart';
import '../../config/routes.dart';

/// Onboarding flow consolidated into a single PageView.
/// Demonstrates Navigator.pushReplacementNamed (requirement 04).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingPage> _pages = [
    _OnboardingPage(
      images: [
        _ImageInfo('assets/images/Vector 7.png', 350, 470, null, null),
        _ImageInfo('assets/images/Group 108.png', 130, 280, 139, 67),
        _ImageInfo('assets/images/Group 107.png', 154.16, 282.3, 136, 173.86),
        _ImageInfo('assets/images/Vector 5.png', 91.26, 39.57, 55, 49),
      ],
      title: 'Tìm hướng dẫn viên địa phương dễ dàng',
      subtitle:
          'Với Fellow4U, bạn có thể tìm hướng dẫn viên địa phương cho chuyến đi và khám phá theo cách bạn muốn.',
    ),
    _OnboardingPage(
      images: [
        _ImageInfo('assets/images/Vector 8.png', 376, 376.03, null, null),
        _ImageInfo('assets/images/Group 99.png', 153.61, 136.68, 50, 176.52),
        _ImageInfo('assets/images/Group 98.png', 154.18, 128.8, 58, 41),
        _ImageInfo('assets/images/Group 101.png', 97.66, 291.52, 160, 138.97),
        _ImageInfo('assets/images/Vector 5.png', 79, 35, 20, 222),
      ],
      title: 'Nhiều tour du lịch khắp thế giới',
      subtitle:
          'Khám phá hàng trăm tour du lịch hấp dẫn với các hướng dẫn viên chuyên nghiệp.',
    ),
    _OnboardingPage(
      images: [
        _ImageInfo('assets/images/Group 177.png', 376, 376.03, null, null),
      ],
      title: 'Trải nghiệm du lịch tuyệt vời',
      subtitle:
          'Kết nối với cộng đồng du lịch và chia sẻ những khoảnh khắc đáng nhớ.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToLogin() {
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  Future<void> _goToNextPage() async {
    if (_currentPage >= _pages.length - 1) {
      return;
    }
    await _pageController.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) => _buildPage(_pages[index]),
          ),
          // Page indicator dots
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i ? Colors.teal : Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
          // Skip / Next / Get Started buttons
          Positioned(
            bottom: 16,
            right: 16,
            left: 16,
            child: _currentPage == _pages.length - 1
                ? ElevatedButton(
                    onPressed: _navigateToLogin,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.green,
                    ),
                    child: const Text('Bắt đầu',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  )
                : Row(
                    children: [
                      TextButton(
                        onPressed: _navigateToLogin,
                        child: const Text(
                          'BỎ QUA',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: _goToNextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        child: const Text('TIẾP THEO'),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(_OnboardingPage page) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 30,
                      child: Container(
                        height: 300,
                        width: 200,
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.shade100,
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                    ...page.images.map((img) {
                      final child = Image.asset(img.asset,
                          width: img.width, height: img.height);
                      if (img.top != null || img.left != null) {
                        return Positioned(
                            top: img.top, left: img.left, child: child);
                      }
                      return child;
                    }),
                  ],
                ),
              ),
            ),
            Text(page.title,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text(page.subtitle,
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final List<_ImageInfo> images;
  final String title;
  final String subtitle;

  _OnboardingPage({
    required this.images,
    required this.title,
    required this.subtitle,
  });
}

class _ImageInfo {
  final String asset;
  final double width;
  final double height;
  final double? top;
  final double? left;

  _ImageInfo(this.asset, this.width, this.height, this.top, this.left);
}
