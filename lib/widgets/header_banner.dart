import 'package:flutter/material.dart';

/// Shared header banner with background image and weather info.
/// Used in home, chat, trips, favourite screens.
class HeaderBanner extends StatelessWidget {
  final String title;
  final String backgroundImage;

  const HeaderBanner({
    super.key,
    required this.title,
    this.backgroundImage = 'assets/images/Mask Group.png',
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(backgroundImage),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 20,
          left: 16,
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Positioned(
          top: 20,
          right: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text("Da Nang",
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 5),
              Row(
                children: const [
                  Icon(Icons.cloud, color: Colors.white, size: 20),
                  SizedBox(width: 5),
                  Text("26°C",
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
