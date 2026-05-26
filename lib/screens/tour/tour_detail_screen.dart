import 'package:flutter/material.dart';

/// Complete data model for tour detail page.
class TourDetailData {
  const TourDetailData({
    required this.id,
    required this.title,
    required this.provider,
    required this.heroImage,
    required this.galleryImages,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.summaryItinerary,
    required this.duration,
    required this.departureDate,
    required this.departurePlace,
    required this.dayOneTitle,
    required this.dayTwoTitle,
    required this.dayOneItems,
    required this.dayTwoItems,
    required this.priceRows,
  });

  final String id;
  final String title;
  final String provider;
  final String heroImage;
  final List<String> galleryImages;
  final double price;
  final double originalPrice;
  final double rating;
  final int reviewCount;
  final String summaryItinerary;
  final String duration;
  final String departureDate;
  final String departurePlace;
  final String dayOneTitle;
  final String dayTwoTitle;
  final List<TourScheduleItem> dayOneItems;
  final List<TourScheduleItem> dayTwoItems;
  final List<TourPriceRow> priceRows;
}

class TourScheduleItem {
  const TourScheduleItem({
    required this.time,
    required this.description,
  });

  final String time;
  final String description;
}

class TourPriceRow {
  const TourPriceRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class TourDetailScreen extends StatefulWidget {
  const TourDetailScreen({super.key, required this.data});

  final TourDetailData data;

  static Future<void> open(BuildContext context, TourDetailData data) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TourDetailScreen(data: data),
      ),
    );
  }

  /// Default data created from Figma specification.
  static const TourDetailData figmaSample = TourDetailData(
    id: 'tour_danang_bana_hoian',
    title: 'Da Nang - Ba Na - Hoi An',
    provider: 'dulichviet',
    heroImage: 'assets/images/dragon-bridge-03 2.png',
    galleryImages: [
      'assets/images/dragon-bridge-03 2.png',
      'assets/images/Mask Group 5.png',
      'assets/images/hoi_an_night_market 1.png',
    ],
    price: 400,
    originalPrice: 450,
    rating: 5.0,
    reviewCount: 145,
    summaryItinerary: 'Da Nang - Ba Na - Hoi An',
    duration: '2 days, 2 nights',
    departureDate: 'Feb 12',
    departurePlace: 'Ho Chi Minh',
    dayOneTitle: 'Ho Chi Minh - Da Nang',
    dayTwoTitle: 'Da Nang - Hoi An',
    dayOneItems: [
      TourScheduleItem(
        time: '6:00AM',
        description:
            'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled.',
      ),
      TourScheduleItem(
        time: '10:00AM',
        description:
            'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled.',
      ),
      TourScheduleItem(
        time: '1:00PM',
        description:
            'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled. It has survived not only five centuries, but also the leap into electronic typesetting, remaining essentially unchanged.',
      ),
      TourScheduleItem(
        time: '8:00PM',
        description:
            'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, when an unknown printer took a galley of type and scrambled.',
      ),
    ],
    dayTwoItems: [
      TourScheduleItem(
        time: '7:00AM',
        description:
            'Breakfast at hotel and transfer to Hoi An ancient town. Visit local coffee spots and heritage streets before lunch.',
      ),
      TourScheduleItem(
        time: '11:30AM',
        description:
            'Enjoy local specialties, free time for shopping and photos, then return to Da Nang city center.',
      ),
      TourScheduleItem(
        time: '6:00PM',
        description:
            'Dinner and airport transfer. End of tour with unforgettable memories in Central Vietnam.',
      ),
    ],
    priceRows: [
      TourPriceRow(label: 'Adult (>10 years old)', value: r'$400.00'),
      TourPriceRow(label: 'Child (5 - 10 years old)', value: r'$320.00'),
      TourPriceRow(label: 'Child (<5 years old)', value: 'Free'),
    ],
  );

  /// Shared mock tours for detail screens in app.
  static const List<TourDetailData> mockCatalog = [
    figmaSample,
    TourDetailData(
      id: 'tour_hanoi_ninhbinh',
      title: 'Ha Noi - Ninh Binh - Trang An',
      provider: 'vietnam.travel',
      heroImage: 'assets/images/Mask Group 7.png',
      galleryImages: [
        'assets/images/Mask Group 7.png',
        'assets/images/vanmieu.png',
        'assets/images/hoguom.png',
      ],
      price: 320,
      originalPrice: 370,
      rating: 4.7,
      reviewCount: 231,
      summaryItinerary: 'Ha Noi - Ninh Binh - Trang An',
      duration: '2 days, 1 night',
      departureDate: 'Mar 08',
      departurePlace: 'Ha Noi',
      dayOneTitle: 'Ha Noi - Ninh Binh',
      dayTwoTitle: 'Trang An - Ha Noi',
      dayOneItems: [
        TourScheduleItem(
          time: '7:00AM',
          description:
              'Depart from Ha Noi to Ninh Binh. Visit Hoa Lu ancient capital and enjoy local lunch with goat specialties.',
        ),
        TourScheduleItem(
          time: '1:30PM',
          description:
              'Boat trip through Trang An landscape complex, discover limestone caves and river scenery.',
        ),
        TourScheduleItem(
          time: '7:00PM',
          description:
              'Check in hotel and free time in Ninh Binh night market. Overnight in Ninh Binh.',
        ),
      ],
      dayTwoItems: [
        TourScheduleItem(
          time: '8:00AM',
          description:
              'Visit Mua Cave viewpoint for panoramic valley photos and countryside cycling.',
        ),
        TourScheduleItem(
          time: '1:00PM',
          description:
              'Lunch then return to Ha Noi. Tour ends in late afternoon.',
        ),
      ],
      priceRows: [
        TourPriceRow(label: 'Adult (>10 years old)', value: r'$320.00'),
        TourPriceRow(label: 'Child (5 - 10 years old)', value: r'$250.00'),
        TourPriceRow(label: 'Child (<5 years old)', value: 'Free'),
      ],
    ),
    TourDetailData(
      id: 'tour_hcm_mekong',
      title: 'Ho Chi Minh - My Tho - Ben Tre',
      provider: 'mekongtrip',
      heroImage: 'assets/images/Mask Group 4.png',
      galleryImages: [
        'assets/images/Mask Group 4.png',
        'assets/images/Mask Group 8.png',
        'assets/images/Mask Group 9.png',
      ],
      price: 280,
      originalPrice: 320,
      rating: 4.5,
      reviewCount: 98,
      summaryItinerary: 'Ho Chi Minh - My Tho - Ben Tre',
      duration: '1 day',
      departureDate: 'Apr 15',
      departurePlace: 'Ho Chi Minh',
      dayOneTitle: 'Ho Chi Minh - Mekong Delta',
      dayTwoTitle: 'Free & Return',
      dayOneItems: [
        TourScheduleItem(
          time: '6:30AM',
          description:
              'Pick up in district 1 and drive to My Tho. Cruise on Tien River with stop at Unicorn island.',
        ),
        TourScheduleItem(
          time: '10:30AM',
          description:
              'Visit coconut candy workshop in Ben Tre and enjoy traditional folk music.',
        ),
        TourScheduleItem(
          time: '1:30PM',
          description:
              'Local lunch, rowing sampan through small canals, then return to Ho Chi Minh city.',
        ),
      ],
      dayTwoItems: [
        TourScheduleItem(
          time: '6:00PM',
          description:
              'Drop off at original meeting point. End of service.',
        ),
      ],
      priceRows: [
        TourPriceRow(label: 'Adult (>10 years old)', value: r'$280.00'),
        TourPriceRow(label: 'Child (5 - 10 years old)', value: r'$220.00'),
        TourPriceRow(label: 'Child (<5 years old)', value: 'Free'),
      ],
    ),
  ];

  @override
  State<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends State<TourDetailScreen> {
  static const Color _primary = Color(0xFF00CEA6);
  static const Color _textDark = Color(0xFF121212);
  static const Color _textBody = Color(0xFF555555);
  static const Color _textMuted = Color(0xFF777777);
  static const Color _line = Color(0xFFDBDBDB);

  int _selectedDay = 1;
  int _heroIndex = 0;
  bool _liked = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHero(d)),
                SliverToBoxAdapter(child: _buildMainInfo(d)),
                SliverToBoxAdapter(child: const SizedBox(height: 16)),
                SliverToBoxAdapter(child: _buildSummaryCard(d)),
                SliverToBoxAdapter(child: const SizedBox(height: 20)),
                SliverToBoxAdapter(child: _buildSchedule(d)),
                SliverToBoxAdapter(child: const SizedBox(height: 20)),
                SliverToBoxAdapter(child: _buildPriceSection(d)),
                const SliverToBoxAdapter(child: SizedBox(height: 120)),
              ],
            ),
          ),
          _buildBottomBookBar(),
        ],
      ),
    );
  }

  Widget _buildHero(TourDetailData d) {
    return SizedBox(
      height: 215,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            itemCount: d.galleryImages.isEmpty ? 1 : d.galleryImages.length,
            onPageChanged: (index) => setState(() => _heroIndex = index),
            itemBuilder: (context, index) {
              final imagePath = d.galleryImages.isEmpty ? d.heroImage : d.galleryImages[index];
              return Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade300),
              );
            },
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x33000000), Color(0x00000000), Color(0x44000000)],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _circleIcon(
                    icon: Icons.arrow_back_ios_new,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  _circleIcon(
                    icon: Icons.share,
                    onTap: _showShareSheet,
                  ),
                  const SizedBox(width: 10),
                  _circleIcon(
                    icon: _liked ? Icons.favorite : Icons.favorite_border,
                    onTap: () => setState(() => _liked = !_liked),
                  ),
                  const SizedBox(width: 10),
                  _circleIcon(
                    icon: _saved ? Icons.bookmark : Icons.bookmark_border,
                    onTap: () => setState(() => _saved = !_saved),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  (d.galleryImages.isEmpty ? 1 : d.galleryImages.length).clamp(1, 5),
                  (index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2.5),
                    child: _indicator(
                      width: _heroIndex == index ? 20 : 10,
                      color: _heroIndex == index ? _primary : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIcon({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.22),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      ),
    );
  }

  Widget _indicator({required double width, required Color color}) {
    return Container(
      width: width,
      height: 2,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildMainInfo(TourDetailData d) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  d.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: _textDark,
                  ),
                ),
              ),
              Text(
                r'$' + d.price.toStringAsFixed(2),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: _primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              ...List.generate(
                5,
                (index) => Padding(
                  padding: EdgeInsets.only(right: 2),
                  child: Icon(
                    index < d.rating.round() ? Icons.star : Icons.star_border,
                    size: 12,
                    color: const Color(0xFFFFC100),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${d.reviewCount} Reviews',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF999999),
                ),
              ),
              const Spacer(),
              Text(
                r'$' + d.originalPrice.toStringAsFixed(2),
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF999999),
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'Provider',
                style: TextStyle(fontSize: 16, color: _textMuted),
              ),
              const SizedBox(width: 12),
              Text(
                d.provider,
                style: const TextStyle(
                  fontSize: 16,
                  color: _primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(TourDetailData d) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Summary',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 14),
            _summaryLine('Itinerary', d.summaryItinerary),
            _summaryLine('Duration', d.duration),
            _summaryLine('Departure Date', d.departureDate),
            _summaryLine('Departure Place', d.departurePlace),
          ],
        ),
      ),
    );
  }

  Widget _summaryLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: _textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              color: _textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchedule(TourDetailData d) {
    final timeline = _selectedDay == 1 ? d.dayOneItems : d.dayTwoItems;
    final title = _selectedDay == 1 ? d.dayOneTitle : d.dayTwoTitle;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.schedule_outlined, color: _textDark, size: 22),
              SizedBox(width: 12),
              Text(
                'Schedule',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _dayChip(day: 1),
              const SizedBox(width: 12),
              _dayChip(day: 2),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 8),
          ...timeline.map(_timelineItem),
        ],
      ),
    );
  }

  Widget _dayChip({required int day}) {
    final active = _selectedDay == day;
    return InkWell(
      onTap: () => setState(() => _selectedDay = day),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        width: day == 1 ? 95 : 83,
        height: 40,
        decoration: BoxDecoration(
          color: active ? _primary : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
        alignment: Alignment.center,
        child: Text(
          'Day $day',
          style: TextStyle(
            fontSize: 14,
            color: active ? Colors.white : _textMuted,
          ),
        ),
      ),
    );
  }

  Widget _timelineItem(TourScheduleItem item) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00BC97),
                  border: Border.all(
                    color: _primary.withValues(alpha: 0.4),
                    width: 4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.time,
                  style: const TextStyle(
                    color: _primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.38,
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

  Widget _buildPriceSection(TourDetailData d) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.monetization_on_outlined, color: _textDark, size: 24),
              SizedBox(width: 10),
              Text(
                'Price',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: _line),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                for (int i = 0; i < d.priceRows.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: _line),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          d.priceRows[i].label,
                          style: const TextStyle(
                            fontSize: 16,
                            color: _textBody,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          d.priceRows[i].value,
                          style: const TextStyle(
                            fontSize: 16,
                            color: _textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBookBar() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(33, 12, 33, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 13,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Da chon BOOK THIS TOUR')),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'BOOK THIS TOUR',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: 135,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showShareSheet() {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Share on',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: _textDark,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _shareItem(
                            ctx,
                            'Facebook',
                            const Color(0xFF3574D1),
                            Icons.facebook,
                          ),
                          _shareItem(
                            ctx,
                            'Google',
                            const Color(0xFFFF3E3E),
                            Icons.g_mobiledata,
                          ),
                          _shareItem(
                            ctx,
                            'Kakao Talk',
                            const Color(0xFFFFE812),
                            Icons.chat_bubble,
                          ),
                          _shareItem(
                            ctx,
                            'Whatsapp',
                            const Color(0xFF1AC021),
                            Icons.call,
                          ),
                          _shareItem(
                            ctx,
                            'Twitter',
                            const Color(0xFF1FA5F0),
                            Icons.flutter_dash,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _shareItem(
    BuildContext sheetContext,
    String label,
    Color bg,
    IconData icon,
  ) {
    return InkWell(
      onTap: () {
        Navigator.of(sheetContext).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Da chon chia se qua $label')),
        );
      },
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: bg == const Color(0xFFFFE812) ? Colors.black : Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: _textBody,
            ),
          ),
        ],
      ),
    );
  }
}
