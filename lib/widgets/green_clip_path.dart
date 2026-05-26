import 'package:flutter/material.dart';

/// Shared curved green AppBar used across auth screens.
/// Extracted to avoid code duplication (was in login, signup, forgot, checkemail).
class GreenClipPath extends StatelessWidget {
  final List<Widget> children;

  const GreenClipPath({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _AppBarClipper(),
      child: Container(
        color: const Color(0xFF00CEA6),
        child: Stack(children: children),
      ),
    );
  }
}

class _AppBarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.quadraticBezierTo(
        size.width / 2, size.height - 60, size.width, size.height);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

/// Reusable auth screen header with decorative images.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      automaticallyImplyLeading: false,
      expandedHeight: 150.0,
      floating: false,
      pinned: false,
      flexibleSpace: FlexibleSpaceBar(
        background: GreenClipPath(
          children: [
            Positioned(
              left: 0,
              top: 20,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Image.asset("assets/images/Group 3.png"),
              ),
            ),
            Positioned(
              left: 205,
              top: 86,
              child: Image.asset("assets/images/Vector 1.png",
                  width: 209, height: 96),
            ),
            Positioned(
              left: 389,
              top: 50.39,
              child: Image.asset("assets/images/Vector.png",
                  width: 73.7, height: 44.22),
            ),
            Positioned(
              left: 315,
              top: 59,
              child: Image.asset("assets/images/Vector 6.png",
                  width: 57, height: 25),
            ),
          ],
        ),
      ),
    );
  }
}
