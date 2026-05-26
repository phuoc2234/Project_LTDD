import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1_fellow4u_1/widgets/cover_image.dart';
import 'package:flutter_application_1_fellow4u_1/tour/tour_news.dart';
import 'package:flutter_application_1_fellow4u_1/tour/tour_news_service.dart';
import 'package:flutter_application_1_fellow4u_1/services/api_service.dart';
import 'package:flutter_application_1_fellow4u_1/models/travel_news_model.dart';
import 'package:flutter_application_1_fellow4u_1/screens/guide/guide_profile_screen.dart';
import 'package:flutter_application_1_fellow4u_1/utils/search_normalize.dart';
import 'package:image_picker/image_picker.dart';

class NextHome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ExplorePage(),
    );
  }
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

/// Static row for journey cards (filtered by search).
class _ExploreJourneyRow {
  const _ExploreJourneyRow({
    required this.imageUrl,
    required this.title,
    required this.date,
    required this.days,
    required this.price,
    required this.likes,
  });
  final String imageUrl;
  final String title;
  final String date;
  final String days;
  final String price;
  final int likes;
}

/// Static row for guide cards (filtered by search).
class _ExploreGuideRow {
  const _ExploreGuideRow({
    required this.id,
    required this.cardImage,
    required this.name,
    required this.location,
    required this.reviews,
    required this.avatarAsset,
    this.headerAsset,
  });
  final String id;
  final String cardImage;
  final String name;
  final String location;
  final int reviews;
  final String avatarAsset;
  final String? headerAsset;
}

/// Static row for experience cards (filtered by search).
class _ExploreExperienceRow {
  const _ExploreExperienceRow({
    required this.imageUrl,
    required this.name,
    required this.location,
    required this.experience,
    this.opensTuanProfile = false,
  });
  final String imageUrl;
  final String name;
  final String location;
  final String experience;
  final bool opensTuanProfile;
}

class _ExplorePageState extends State<ExplorePage> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  String _searchQuery = '';
  List<_ExploreGuideRow> _guides = const [];
  bool _isLoadingGuides = false;
  String? _guideError;

  static const List<_ExploreJourneyRow> _kJourneys = [
    _ExploreJourneyRow(
      imageUrl: 'assets/images/Mask Group 1.png',
      title: 'Da Nang - Ba Na - Hoi An',
      date: 'Jan 30, 2020',
      days: '3 days',
      price: '\$400.00',
      likes: 1247,
    ),
    _ExploreJourneyRow(
      imageUrl: 'assets/images/Mask Group 2.png',
      title: 'Thailand',
      date: 'Jan 30, 2020',
      days: '3 days',
      price: '\$600.00',
      likes: 1247,
    ),
    _ExploreJourneyRow(
      imageUrl: 'assets/images/Mask Group 2.png',
      title: 'Thailand',
      date: 'Jan 30, 2020',
      days: '3 days',
      price: '\$600.00',
      likes: 1247,
    ),
  ];

  static const List<_ExploreGuideRow> _kGuides = [
    _ExploreGuideRow(
      id: 'fallback_guide_1',
      cardImage: 'assets/images/Tuan.png',
      name: 'Tuan Tran',
      location: 'Danang, Vietnam',
      reviews: 127,
      avatarAsset: 'assets/images/Tuan Tran 2.png',
      headerAsset: 'assets/images/dragon-bridge-03 2.png',
    ),
    _ExploreGuideRow(
      id: 'fallback_guide_2',
      cardImage: 'assets/images/Emmy.png',
      name: 'Emmy',
      location: 'Hanoi, Vietnam',
      reviews: 127,
      avatarAsset: 'assets/images/Emmy.png',
      headerAsset: 'assets/images/hoguom.png',
    ),
    _ExploreGuideRow(
      id: 'fallback_guide_3',
      cardImage: 'assets/images/Tuan.png',
      name: 'Another Guide',
      location: 'HCM City, Vietnam',
      reviews: 102,
      avatarAsset: 'assets/images/Tuan.png',
    ),
    _ExploreGuideRow(
      id: 'fallback_guide_4',
      cardImage: 'assets/images/Emmy.png',
      name: 'Guide Name',
      location: 'Hue, Vietnam',
      reviews: 85,
      avatarAsset: 'assets/images/Emmy.png',
      headerAsset: 'assets/images/hoi_an_night_market 1.png',
    ),
  ];

  static const List<_ExploreExperienceRow> _kExperiences = [
    _ExploreExperienceRow(
      imageUrl: 'assets/images/Tuan.png',
      name: 'Tuan Tran',
      location: 'Danang, Vietnam',
      experience: 'Scenic Tours',
      opensTuanProfile: true,
    ),
    _ExploreExperienceRow(
      imageUrl: 'assets/images/Emmy.png',
      name: 'Emmy',
      location: 'Hanoi, Vietnam',
      experience: 'Historical Tours',
    ),
    _ExploreExperienceRow(
      imageUrl: 'assets/images/Tuan.png',
      name: 'Another Guide',
      location: 'HCM, Vietnam',
      experience: 'Beach Tours',
    ),
    _ExploreExperienceRow(
      imageUrl: 'assets/images/Emmy.png',
      name: 'Guide Name',
      location: 'Hue, Vietnam',
      experience: 'Cultural Tours',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _guides = List<_ExploreGuideRow>.from(_kGuides);
    _loadBestGuides();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Iterable<_ExploreJourneyRow> get _filteredJourneys => _kJourneys.where(
        (j) => textMatchesSearch(
            _searchQuery, '${j.title} ${j.date} ${j.days} ${j.price}'),
      );

  Iterable<_ExploreGuideRow> get _filteredGuides => _guides.where(
        (g) => textMatchesSearch(_searchQuery, '${g.name} ${g.location}'),
      );

  Iterable<_ExploreExperienceRow> get _filteredExperiences =>
      _kExperiences.where(
        (e) => textMatchesSearch(
            _searchQuery, '${e.name} ${e.location} ${e.experience}'),
      );

  void _openGuideProfile(BuildContext context, _ExploreGuideRow g) {
    GuideProfileScreen.open(
      context,
      name: g.name,
      avatarAsset: g.avatarAsset,
      location: g.location,
      reviewCount: g.reviews,
      headerAsset: g.headerAsset ?? 'assets/images/hoguom.png',
    );
  }

  Future<void> _loadBestGuides() async {
    setState(() {
      _isLoadingGuides = true;
      _guideError = null;
    });
    try {
      final guides = await _apiService.fetchGuides();
      if (!mounted) return;
      setState(() {
        _guides = guides
            .map(
              (item) => _ExploreGuideRow(
                id: item.id,
                cardImage: item.cardImage,
                name: item.name,
                location: item.location,
                reviews: item.reviews,
                avatarAsset: item.avatarAsset,
                headerAsset: item.headerAsset,
              ),
            )
            .toList();
        _isLoadingGuides = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _guideError = error.toString().replaceFirst('Exception: ', '');
        _isLoadingGuides = false;
      });
    }
  }

  Future<void> _openGuideForm({_ExploreGuideRow? guide}) async {
    final nameCtrl = TextEditingController(text: guide?.name ?? '');
    final locationCtrl = TextEditingController(text: guide?.location ?? '');
    final reviewsCtrl =
        TextEditingController(text: (guide?.reviews ?? 0).toString());
    final cardImageCtrl = TextEditingController(text: guide?.cardImage ?? '');
    final avatarCtrl = TextEditingController(text: guide?.avatarAsset ?? '');
    final headerCtrl = TextEditingController(
      text: guide?.headerAsset ?? 'assets/images/hoguom.png',
    );

    Future<void> pickIntoController(TextEditingController controller) async {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final lower = picked.name.toLowerCase();
      final mimeType = lower.endsWith('.png')
          ? 'image/png'
          : lower.endsWith('.webp')
              ? 'image/webp'
              : lower.endsWith('.gif')
                  ? 'image/gif'
                  : 'image/jpeg';
      controller.text = 'data:$mimeType;base64,${base64Encode(bytes)}';
    }

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(guide == null ? 'Them guide moi' : 'Cap nhat guide'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name')),
              TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'Location')),
              TextField(
                controller: reviewsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Reviews'),
              ),
              TextField(
                  controller: cardImageCtrl,
                  decoration: const InputDecoration(labelText: 'Card image')),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => pickIntoController(cardImageCtrl),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Tai card image tu may'),
                ),
              ),
              TextField(
                  controller: avatarCtrl,
                  decoration: const InputDecoration(labelText: 'Avatar')),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => pickIntoController(avatarCtrl),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Tai avatar tu may'),
                ),
              ),
              TextField(
                  controller: headerCtrl,
                  decoration: const InputDecoration(labelText: 'Header image')),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => pickIntoController(headerCtrl),
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Tai header image tu may'),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Luu'),
          ),
        ],
      ),
    );
    if (shouldSave != true) return;

    try {
      final reviews = int.tryParse(reviewsCtrl.text.trim()) ?? 0;
      if (guide == null) {
        await _apiService.createGuide(
          name: nameCtrl.text.trim(),
          location: locationCtrl.text.trim(),
          reviews: reviews,
          cardImage: cardImageCtrl.text.trim(),
          avatarAsset: avatarCtrl.text.trim(),
          headerAsset: headerCtrl.text.trim(),
        );
      } else {
        await _apiService.updateGuide(
          guide.id,
          name: nameCtrl.text.trim(),
          location: locationCtrl.text.trim(),
          reviews: reviews,
          cardImage: cardImageCtrl.text.trim(),
          avatarAsset: avatarCtrl.text.trim(),
          headerAsset: headerCtrl.text.trim(),
        );
      }
      if (!mounted) return;
      await _loadBestGuides();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(guide == null ? 'Da tao guide moi.' : 'Da cap nhat guide.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _deleteGuide(_ExploreGuideRow guide) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xac nhan'),
        content: Text('Ban co chac chan muon xoa guide "${guide.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _apiService.deleteGuide(guide.id);
      if (!mounted) return;
      await _loadBestGuides();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Da xoa guide.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 60),
              _buildSectionTitle("Top Journeys"),
              _buildJourneyList(),
              SizedBox(height: 60),
              _buildBestGuidesSection(context),
              SizedBox(height: 60),
              _buildTopExperienceSection(context),
              SizedBox(height: 60),
              const FeaturedToursSection(),
              SizedBox(height: 60),
              const NewsCrudSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildBackgroundImage('assets/images/Mask Group.png', 200),
        Positioned(
          top: 20,
          left: 16,
          child: Text(
            "Explore",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Positioned(
          top: 20,
          right: 16,
          child: _buildWeatherInfo(),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: -30,
          child: _buildSearchField(),
        ),
      ],
    );
  }

  Widget _buildBackgroundImage(String imageUrl, double height) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildWeatherInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          "Da Nang",
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        SizedBox(height: 5),
        Row(
          children: [
            Icon(Icons.cloud, color: Colors.white, size: 20),
            SizedBox(width: 5),
            Text("26°C", style: TextStyle(color: Colors.white, fontSize: 16)),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
              color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => setState(() => _searchQuery = v),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          prefixIcon: Icon(Icons.search, color: Colors.grey),
          hintText: "Hi, where do you want to explore?",
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 0),
          suffixIcon: _searchQuery.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Xóa',
                  icon: Icon(Icons.clear, color: Colors.grey[600]),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildJourneyList() {
    final items = _filteredJourneys.toList();
    if (items.isEmpty) {
      return SizedBox(
        height: 250,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              _searchQuery.trim().isEmpty
                  ? 'Chưa có hành trình.'
                  : 'Không có hành trình phù hợp với "$_searchQuery".',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700], fontSize: 15),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: 250,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: items
            .map(
              (j) => JourneyCard(
                imageUrl: j.imageUrl,
                title: j.title,
                date: j.date,
                days: j.days,
                price: j.price,
                likes: j.likes,
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildBestGuidesSection(BuildContext context) {
    final guides = _filteredGuides.toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Best Guides",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  IconButton(
                    onPressed: () => _openGuideForm(),
                    icon: const Icon(Icons.add_circle_outline,
                        color: Colors.teal),
                  ),
                  TextButton(
                    onPressed: _loadBestGuides,
                    child: Text("Reload",
                        style: TextStyle(fontSize: 16, color: Colors.blue)),
                  ),
                ],
              ),
            ],
          ),
          _isLoadingGuides
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _guideError != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _guideError!,
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: _loadBestGuides,
                              child: const Text('Thu lai'),
                            ),
                          ],
                        ),
                      )
                    : guides.isEmpty
                        ? Center(
                            child: Text(
                              _searchQuery.trim().isEmpty
                                  ? 'Chưa có hướng dẫn viên.'
                                  : 'Không có hướng dẫn viên phù hợp.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          )
                        : GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 20,
                              mainAxisSpacing: 20,
                              childAspectRatio: 0.78,
                            ),
                            itemCount: guides.length,
                            itemBuilder: (context, index) {
                              final g = guides[index];
                              return GuideCard(
                                imageUrl: g.cardImage,
                                name: g.name,
                                location: g.location,
                                reviews: g.reviews,
                                onTap: () => _openGuideProfile(context, g),
                                onEdit: () => _openGuideForm(guide: g),
                                onDelete: () => _deleteGuide(g),
                              );
                            },
                          ),
        ],
      ),
    );
  }

  Widget _buildTopExperienceSection(BuildContext context) {
    final experiences = _filteredExperiences.toList();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Top Experiences",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          SizedBox(
            height: 250,
            child: experiences.isEmpty
                ? Center(
                    child: Text(
                      _searchQuery.trim().isEmpty
                          ? 'Chưa có trải nghiệm.'
                          : 'Không có trải nghiệm phù hợp.',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  )
                : ListView(
                    scrollDirection: Axis.horizontal,
                    children: experiences
                        .map(
                          (e) => ExperienceCard(
                            imageUrl: e.imageUrl,
                            name: e.name,
                            location: e.location,
                            experience: e.experience,
                            onGuideTap: e.opensTuanProfile
                                ? () => GuideProfileScreen.open(
                                      context,
                                      name: 'Tuan Tran',
                                      avatarAsset:
                                          'assets/images/Tuan Tran 2.png',
                                      location: 'Danang, Vietnam',
                                      reviewCount: 127,
                                      headerAsset:
                                          'assets/images/dragon-bridge-03 2.png',
                                    )
                                : null,
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class JourneyCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String date;
  final String days;
  final String price;
  final int likes;

  JourneyCard({
    required this.imageUrl,
    required this.title,
    required this.date,
    required this.days,
    required this.price,
    required this.likes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: EdgeInsets.only(left: 16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(10)),
                      child: Image.asset(imageUrl,
                          height: 120,
                          width: double.infinity,
                          fit: BoxFit.cover),
                    ),
                    Positioned(
                      bottom: 8, // Adjust the distance from the bottom
                      left: 8, // Adjust the distance from the left
                      child: Row(
                        children: [
                          Row(
                            children: List.generate(
                                5,
                                (index) => Icon(Icons.star,
                                    color: Colors.yellow, size: 16)),
                          ), // 5 star icons
                          SizedBox(width: 4),
                          Text(
                            "$likes likes",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.calendar_today,
                              size: 16, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(date),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 16, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(days),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            price,
                            style: TextStyle(
                              color:
                                  Colors.green, // Price color changed to green
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class GuideCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String location;
  final int reviews;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  GuideCard({
    required this.imageUrl,
    required this.name,
    required this.location,
    required this.reviews,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                  child: CoverImage(
                    src: imageUrl,
                    height: 100,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                if (onEdit != null || onDelete != null)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      onSelected: (value) {
                        if (value == 'edit') {
                          onEdit?.call();
                        }
                        if (value == 'delete') {
                          onDelete?.call();
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem<String>(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                    ),
                  ),
                Positioned(
                  bottom: 8, // Adjust position to be at the bottom
                  left: 8,
                  child: Column(
                    children: [
                      Row(
                        children: List.generate(
                            5,
                            (index) => Icon(Icons.star,
                                color: Colors.yellow, size: 16)),
                      ),
                      SizedBox(width: 4),
                      Text(
                        "$reviews Reviews",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          // backgroundColor: Colors.black.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.location_on, color: Colors.green, size: 16),
                      SizedBox(width: 4),
                      Text(
                        location,
                        style: TextStyle(color: Colors.green),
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
}

class ExperienceCard extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String location;
  final String experience;
  final VoidCallback? onGuideTap;

  ExperienceCard({
    required this.imageUrl,
    required this.name,
    required this.location,
    required this.experience,
    this.onGuideTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onGuideTap,
      child: Container(
        width: 210,
        height: 500,
        margin: EdgeInsets.only(left: 2),
        child: Card(
          child: Stack(
            children: [
              Positioned(
                child: Image.asset(
                  'assets/images/Mask Group 3.png',
                  fit: BoxFit.cover,
                  width: 206,
                  height: 259,
                ),
              ),
              Positioned(
                top: 90,
                left: 10,
                child: Container(
                  width: 60, // Increased the size for better visibility
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color.fromARGB(255, 0, 150,
                          50), // Color of the border (matches screenshot)
                      width: 3.0, // Thickness of the border
                    ),
                    image: DecorationImage(
                      image: AssetImage(imageUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                child: Container(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.star, color: Colors.yellow, size: 20),
                ),
              ),
              Positioned(
                bottom: 16,
                right: 16,
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        location,
                        style: TextStyle(
                          color: Colors.black87,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        experience,
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Featured Tours — có retry + dữ liệu mẫu khi API lỗi/timeout (Render, CORS web).
class FeaturedToursSection extends StatefulWidget {
  const FeaturedToursSection({super.key});

  @override
  State<FeaturedToursSection> createState() => _FeaturedToursSectionState();
}

class _FeaturedToursSectionState extends State<FeaturedToursSection> {
  final ApiService _apiService = ApiService();
  late Future<List<Tour>> _future;

  @override
  void initState() {
    super.initState();
    _future = TourService().fetchTours();
  }

  void _retry() {
    setState(() {
      _future = TourService().fetchTours();
    });
  }

  Future<void> _refreshTours() async {
    setState(() {
      _future = TourService().fetchTours();
    });
    await _future;
  }

  Future<void> _showTourForm({Tour? tour}) async {
    final messenger = ScaffoldMessenger.of(context);
    final imageController = TextEditingController(text: tour?.imageUrl ?? '');
    final titleController = TextEditingController(text: tour?.title ?? '');
    final dateController = TextEditingController(text: tour?.date ?? '');
    final priceController = TextEditingController(text: tour?.price ?? '');
    final daysController = TextEditingController(text: tour?.days ?? '');

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(tour == null ? 'Them tour moi' : 'Cap nhat tour'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: 'Image URL'),
                ),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: dateController,
                  decoration: const InputDecoration(labelText: 'Date'),
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                ),
                TextField(
                  controller: daysController,
                  decoration: const InputDecoration(labelText: 'Days'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Huy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Luu'),
            ),
          ],
        );
      },
    );

    if (shouldSave != true) return;
    if (imageController.text.trim().isEmpty ||
        titleController.text.trim().isEmpty ||
        dateController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        daysController.text.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui long nhap day du thong tin tour.')),
      );
      return;
    }

    try {
      if (tour == null) {
        await _apiService.createTour(
          imageUrl: imageController.text.trim(),
          title: titleController.text.trim(),
          date: dateController.text.trim(),
          price: priceController.text.trim(),
          days: daysController.text.trim(),
        );
      } else {
        await _apiService.updateTour(
          tour.id,
          imageUrl: imageController.text.trim(),
          title: titleController.text.trim(),
          date: dateController.text.trim(),
          price: priceController.text.trim(),
          days: daysController.text.trim(),
        );
      }
      if (!mounted) return;
      await _refreshTours();
      messenger.showSnackBar(
        SnackBar(
          content:
              Text(tour == null ? 'Da tao tour moi.' : 'Da cap nhat tour.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _showTourDetail(String id) async {
    try {
      final tour = await _apiService.fetchTourById(id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Chi tiet tour'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Title: ${tour.title}'),
                Text('Date: ${tour.date}'),
                Text('Price: ${tour.price}'),
                Text('Days: ${tour.days}'),
                Text('Image: ${tour.imageUrl}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Dong'),
              ),
            ],
          );
        },
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _deleteTour(Tour tour) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xac nhan'),
        content: Text('Ban co chac chan muon xoa tour "${tour.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Huy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xoa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _apiService.deleteTour(tour.id);
      if (!mounted) return;
      await _refreshTours();
      messenger.showSnackBar(
        const SnackBar(content: Text('Da xoa tour.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildSectionTitle('Featured Tours'),
              const Spacer(),
              IconButton(
                onPressed: () => _showTourForm(),
                icon: const Icon(Icons.add_circle_outline, color: Colors.teal),
                tooltip: 'Them tour',
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 350,
            child: FutureBuilder<List<Tour>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  final msg = snapshot.error.toString().replaceFirst(
                        'Exception: ',
                        '',
                      );
                  return ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Không tải được tour từ máy chủ:\n$msg',
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: _retry,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Thử lại'),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Hiển thị dữ liệu mẫu:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...TourService.demoTours().map(
                        (t) => _buildTourCard(
                          id: t.id,
                          imageUrl: t.imageUrl,
                          title: t.title,
                          date: t.date,
                          price: t.price,
                          days: t.days,
                        ),
                      ),
                    ],
                  );
                }
                final tourList = snapshot.data ?? [];
                if (tourList.isEmpty) {
                  return const Center(child: Text('Chưa có tour.'));
                }
                return ListView.builder(
                  itemCount: tourList.length,
                  itemBuilder: (context, index) {
                    final tour = tourList[index];
                    return _buildTourCard(
                      id: tour.id,
                      imageUrl: tour.imageUrl,
                      title: tour.title,
                      date: tour.date,
                      price: tour.price,
                      days: tour.days,
                      onViewDetail: tour.id.isEmpty
                          ? null
                          : () => _showTourDetail(tour.id),
                      onEdit: tour.id.isEmpty
                          ? null
                          : () => _showTourForm(tour: tour),
                      onDelete:
                          tour.id.isEmpty ? null : () => _deleteTour(tour),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Widget _buildFeaturedToursSection() {
//   return Padding(
//     padding: const EdgeInsets.symmetric(horizontal: 16),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionTitle("Featured Tours"),
//         SizedBox(height: 10),
//         Container(
//           height: 350,
//           child: ListView(
//             scrollDirection: Axis.vertical,
//             children: [
//               _buildTourCard(
//                 imageUrl: 'assets/images/Mask Group 4.png',
//                 title: "Da Nang - Ba Na - Hoi An",
//                 date: "Jan 30, 2020",
//                 price: "\$400.00",
//                 days: "3 days",
//               ),
//               _buildTourCard(
//                 imageUrl: 'assets/images/Mask Group 5.png',
//                 title: "Melbourne - Sydney",
//                 date: "Jun 30, 2020",
//                 price: "\$600.00",
//                 days: "5 days",
//               ),
//               _buildTourCard(
//                 imageUrl: 'assets/images/Mask Group 6.png',
//                 title: "Hanoi - Ha Long Bay",
//                 date: "Jan 28, 2020",
//                 price: "\$300.00",
//                 days: "3 days",
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }

Widget _buildTourCard({
  String? id,
  required String imageUrl,
  required String title,
  required String date,
  required String price,
  required String days,
  VoidCallback? onViewDetail,
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
  // Define a boolean to keep track of the favorite status
  bool isFavorite = false;

  // Define a function to toggle the favorite status
  void toggleFavorite() {
    isFavorite = !isFavorite;
  }

  return StatefulBuilder(
    builder: (BuildContext context, StateSetter setState) {
      return Container(
        margin: EdgeInsets.symmetric(vertical: 10),
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                child: CoverImage(
                  src: imageUrl,
                  height: 150,
                  width: double.infinity,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Row(
                            children: [
                              Icon(Icons.calendar_today,
                                  color: Colors.grey, size: 16),
                              SizedBox(width: 4),
                              Text(date),
                            ],
                          ),
                          Row(
                            children: [
                              Icon(Icons.timer, color: Colors.grey, size: 16),
                              SizedBox(width: 10),
                              Text(days),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            children: [
                              OutlinedButton(
                                onPressed: onViewDetail,
                                child: const Text('Detail'),
                              ),
                              OutlinedButton(
                                onPressed: onEdit,
                                child: const Text('Edit'),
                              ),
                              OutlinedButton(
                                onPressed: onDelete,
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: isFavorite ? Colors.green : Colors.red,
                          ),
                          onPressed: () {
                            setState(() {
                              toggleFavorite();
                            });
                          },
                        ),
                        SizedBox(height: 10),
                        Text(price, style: TextStyle(color: Colors.green)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class NewsCrudSection extends StatefulWidget {
  const NewsCrudSection({super.key});

  @override
  State<NewsCrudSection> createState() => _NewsCrudSectionState();
}

class _NewsCrudSectionState extends State<NewsCrudSection> {
  final ApiService _apiService = ApiService();
  List<TravelNewsModel> _news = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'travel-news';

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _apiService.fetchNews(category: _selectedCategory);
      if (!mounted) return;
      setState(() {
        _news = data;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _openNewsForm({TravelNewsModel? item}) async {
    final messenger = ScaffoldMessenger.of(context);
    final imageCtrl = TextEditingController(text: item?.imageUrl ?? '');
    final titleCtrl = TextEditingController(text: item?.title ?? '');
    final dateCtrl = TextEditingController(text: item?.date ?? '');
    String category = item?.category ?? _selectedCategory;

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(item == null ? 'Them news moi' : 'Cap nhat news'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: imageCtrl,
                      decoration: const InputDecoration(labelText: 'Image URL'),
                    ),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Title'),
                    ),
                    TextField(
                      controller: dateCtrl,
                      decoration: const InputDecoration(labelText: 'Date'),
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      items: const [
                        DropdownMenuItem(
                          value: 'travel-news',
                          child: Text('travel-news'),
                        ),
                        DropdownMenuItem(
                          value: 'favourite-news',
                          child: Text('favourite-news'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => category = value);
                        }
                      },
                      decoration: const InputDecoration(labelText: 'Category'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Huy'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Luu'),
                ),
              ],
            );
          },
        );
      },
    );
    if (shouldSave != true) return;

    try {
      if (item == null) {
        await _apiService.createNews(
          imageUrl: imageCtrl.text.trim(),
          title: titleCtrl.text.trim(),
          date: dateCtrl.text.trim(),
          category: category,
        );
      } else {
        await _apiService.updateNews(
          item.id,
          imageUrl: imageCtrl.text.trim(),
          title: titleCtrl.text.trim(),
          date: dateCtrl.text.trim(),
          category: category,
        );
      }
      if (!mounted) return;
      await _loadNews();
      messenger.showSnackBar(
        SnackBar(
          content:
              Text(item == null ? 'Da tao news moi.' : 'Da cap nhat news.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _showDetail(TravelNewsModel item) async {
    try {
      final detail = await _apiService.fetchNewsById(item.id);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            title: const Text('Chi tiet news'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Title: ${detail.title}'),
                Text('Date: ${detail.date}'),
                Text('Category: ${detail.category}'),
                Text('Image: ${detail.imageUrl}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Dong'),
              ),
            ],
          );
        },
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  Future<void> _deleteNews(TravelNewsModel item) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xac nhan'),
        content: Text('Ban co chac chan muon xoa "${item.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _apiService.deleteNews(item.id);
      if (!mounted) return;
      await _loadNews();
      messenger.showSnackBar(
        const SnackBar(content: Text('Da xoa news.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(error.toString().replaceFirst('Exception: ', ''))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildSectionTitle('Travel News'),
              const Spacer(),
              DropdownButton<String>(
                value: _selectedCategory,
                items: const [
                  DropdownMenuItem(
                    value: 'travel-news',
                    child: Text('travel-news'),
                  ),
                  DropdownMenuItem(
                    value: 'favourite-news',
                    child: Text('favourite-news'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                    _loadNews();
                  }
                },
              ),
              IconButton(
                onPressed: () => _openNewsForm(),
                icon: const Icon(Icons.add_circle_outline, color: Colors.teal),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Column(
              children: [
                Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _loadNews,
                  child: const Text('Thu lai'),
                ),
              ],
            )
          else
            ..._news.map((item) => _newsCard(item)),
        ],
      ),
    );
  }

  Widget _newsCard(TravelNewsModel item) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
              child: CoverImage(
                src: item.imageUrl,
                height: 100,
                width: double.infinity,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${item.date} • ${item.category}'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      OutlinedButton(
                        onPressed: () => _showDetail(item),
                        child: const Text('Detail'),
                      ),
                      OutlinedButton(
                        onPressed: () => _openNewsForm(item: item),
                        child: const Text('Edit'),
                      ),
                      OutlinedButton(
                        onPressed: () => _deleteNews(item),
                        child: const Text('Delete'),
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
}

Widget _buildSectionTitle(String title) {
  return Text(
    title,
    style: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  );
}
