import 'dart:convert';

import 'package:flutter/material.dart';

import 'trip_information_screen.dart';
import '../tour/tour_detail_screen.dart';
import '../../widgets/cover_image.dart';

/// Guide profile screen — layout aligned with Figma "Guide Page".
class GuideProfileScreen extends StatelessWidget {
  final String name;
  final String avatarAsset;
  final String location;
  final int reviewCount;
  final String headerAsset;

  const GuideProfileScreen({
    super.key,
    required this.name,
    required this.avatarAsset,
    required this.location,
    required this.reviewCount,
    this.headerAsset = 'assets/images/hoguom.png',
  });

  /// Opens this screen with [MaterialPageRoute] (used from home / lists).
  static Future<void> open(
    BuildContext context, {
    required String name,
    required String avatarAsset,
    required String location,
    required int reviewCount,
    String headerAsset = 'assets/images/hoguom.png',
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => GuideProfileScreen(
          name: name,
          avatarAsset: avatarAsset,
          location: location,
          reviewCount: reviewCount,
          headerAsset: headerAsset,
        ),
      ),
    );
  }

  static const Color _primary = Color(0xFF00CEA6);
  static const Color _star = Color(0xFFFFC100);
  static const Color _textDark = Color(0xFF121212);
  static const Color _textBody = Color(0xFF333333);
  static const Color _textMuted = Color(0xFF555555);
  static const Color _textGray = Color(0xFF777777);

  ImageProvider _imageProvider(String source) {
    final value = source.trim();
    if (value.startsWith('data:image/')) {
      try {
        final encoded = value.substring(value.indexOf(',') + 1);
        return MemoryImage(base64Decode(encoded));
      } catch (_) {
        return const AssetImage('assets/images/Emmy.png');
      }
    }
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return NetworkImage(value);
    }
    return AssetImage(value.isEmpty ? 'assets/images/Emmy.png' : value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              ...List.generate(
                                5,
                                (_) => const Icon(Icons.star,
                                    size: 14, color: _star),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '$reviewCount Reviews',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: ['Vietnamese', 'English', 'Korean']
                                .map(
                                  (l) => Chip(
                                    label: Text(l,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: _textMuted)),
                                    backgroundColor: const Color(0xFFF5F5F5),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 0),
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on,
                                  color: _primary, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                location,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: _primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Material(
                              elevation: 6,
                              shadowColor: _primary.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                              child: InkWell(
                                onTap: () {
                                  final city = location.split(',').first.trim();
                                  Navigator.of(context).push<void>(
                                    MaterialPageRoute<void>(
                                      builder: (_) => TripInformationScreen(
                                        guideName: name,
                                        initialCity: city.isEmpty
                                            ? 'Danang'
                                            : city,
                                      ),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _primary,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'CHOOSE THIS GUIDE',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Short introduction: Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book.',
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.38,
                              color: _textBody,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _buildVideoSection(),
                          const SizedBox(height: 24),
                          _buildPricingTable(),
                          const SizedBox(height: 28),
                          const Text(
                            'My Experiences',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _experienceCard(
                            title: '2 Hour Bicycle Tour exploring Hoian',
                            place: 'Hoian, Vietnam',
                            date: 'Jan 25, 2020',
                            likes: 1234,
                            mainImage: 'assets/images/hoi_an_night_market 1.png',
                            onTap: () => TourDetailScreen.open(
                              context,
                              TourDetailScreen.figmaSample,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _experienceCard(
                            title: 'Food tour in Danang',
                            place: 'Danang, Vietnam',
                            date: 'Jan 20, 2020',
                            likes: 234,
                            mainImage: 'assets/images/dragon-bridge-03 2.png',
                            onTap: () => TourDetailScreen.open(
                              context,
                              TourDetailScreen.figmaSample,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Reviews',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  color: _textDark,
                                ),
                              ),
                              TextButton(
                                onPressed: () {},
                                child: const Text(
                                  'SEE MORE',
                                  style: TextStyle(
                                    color: _primary,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _reviewTile(
                            name: 'Pena Valdez',
                            date: 'Jan 22, 2020',
                            text:
                                'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled it to make a type specimen book. It has survived not only five centuries.',
                            avatar: 'assets/images/Emmy.png',
                          ),
                          _reviewTile(
                            name: 'Daehyun',
                            date: 'Jan 22, 2020',
                            text:
                                'Many desktop publishing packages and web page editors now use Lorem Ipsum as their default model text, and a search for \'lorem ipsum\'',
                            avatar: 'assets/images/Khai 2.png',
                          ),
                          _reviewTile(
                            name: 'Burns Marks',
                            date: 'Jan 22, 2020',
                            text:
                                'There are many variations of passages of Lorem Ipsum available, but the majority have suffered alteration in some form, by injected humour, or randomised words which don\'t look even slightly believable.',
                            avatar: 'assets/images/Tuan.png',
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Home indicator bar (iOS style)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 8, top: 8),
              child: Center(
                child: Container(
                  width: 135,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    const headerH = 156.0;
    return SizedBox(
      height: headerH + 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: headerH,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CoverImage(
                  src: headerAsset,
                  fit: BoxFit.cover,
                ),
                Container(color: Colors.black.withValues(alpha: 0.25)),
                SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            top: headerH - 40,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 40,
                backgroundColor: const Color(0xFFC4C4C4),
                backgroundImage: _imageProvider(avatarAsset),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoSection() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AspectRatio(
            aspectRatio: 343 / 193,
            child: Image.asset(
              'assets/images/Tuan Tran 2.png',
              fit: BoxFit.cover,
            ),
          ),
          Container(
            color: Colors.black.withValues(alpha: 0.2),
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.play_arrow_rounded,
              size: 36,
              color: _primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingTable() {
    const border = Color(0xFFDBDBDB);
    final rows = [
      ('1 - 3 Travelers', r'$10/ hour'),
      ('4 - 6 Travelers', r'$14/ hour'),
      ('7 - 9 Travelers', r'$17/ hour'),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    rows[i].$1,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _textMuted,
                    ),
                  ),
                  Text(
                    rows[i].$2,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _textDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _experienceCard({
    required String title,
    required String place,
    required String date,
    required int likes,
    required String mainImage,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
              child: SizedBox(
                height: 178,
                width: double.infinity,
                child: Image.asset(mainImage, fit: BoxFit.cover),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: _primary, size: 14),
                      const SizedBox(width: 2),
                      Text(
                        place,
                        style: const TextStyle(fontSize: 12, color: _primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        date,
                        style: const TextStyle(fontSize: 14, color: _textGray),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.favorite, color: _primary, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '$likes Likes',
                            style: const TextStyle(
                                fontSize: 12, color: _textGray),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reviewTile({
    required String name,
    required String date,
    required String text,
    required String avatar,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 25,
            backgroundImage: AssetImage(avatar),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: _textBody,
                      ),
                    ),
                    Text(
                      date,
                      style: const TextStyle(fontSize: 12, color: _textGray),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(
                    5,
                    (_) => const Icon(Icons.star, size: 11, color: _star),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: _textBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
