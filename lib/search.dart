import 'package:flutter/material.dart';

import 'package:flutter_application_1_fellow4u_1/screens/guide/guide_profile_screen.dart';
import 'package:flutter_application_1_fellow4u_1/screens/tour/tour_detail_screen.dart';
import 'package:flutter_application_1_fellow4u_1/utils/search_normalize.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _GuideSearchItem {
  const _GuideSearchItem({
    required this.name,
    required this.location,
    required this.reviews,
    required this.image,
    required this.avatar,
    required this.header,
    this.rating = 5,
  });

  final String name;
  final String location;
  final int reviews;
  final String image;
  final String avatar;
  final String header;
  final int rating;
}

class _TourSearchItem {
  const _TourSearchItem({
    required this.title,
    required this.date,
    required this.days,
    required this.price,
    required this.likes,
    required this.image,
    this.liked = false,
  });

  final String title;
  final String date;
  final String days;
  final String price;
  final int likes;
  final String image;
  final bool liked;
}

class _SearchFilterState {
  const _SearchFilterState({
    required this.showGuides,
    required this.showTours,
    required this.selectedLanguages,
    required this.dateText,
    required this.fee,
  });

  final bool showGuides;
  final bool showTours;
  final Set<String> selectedLanguages;
  final String dateText;
  final String fee;

  _SearchFilterState copyWith({
    bool? showGuides,
    bool? showTours,
    Set<String>? selectedLanguages,
    String? dateText,
    String? fee,
  }) {
    return _SearchFilterState(
      showGuides: showGuides ?? this.showGuides,
      showTours: showTours ?? this.showTours,
      selectedLanguages: selectedLanguages ?? this.selectedLanguages,
      dateText: dateText ?? this.dateText,
      fee: fee ?? this.fee,
    );
  }

  static const initial = _SearchFilterState(
    showGuides: true,
    showTours: true,
    selectedLanguages: <String>{},
    dateText: '',
    fee: '',
  );
}

class _SearchPageState extends State<SearchPage> {
  static const Color _primary = Color(0xFF00CEA6);
  static const Color _textDark = Color(0xFF121212);

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _showResults = false;
  _SearchFilterState _filters = _SearchFilterState.initial;

  static const List<String> _popular = [
    'Danang, Vietnam',
    'Ho Chi Minh, Vietnam',
    'Venice, Italy',
  ];

  static const List<_GuideSearchItem> _guides = [
    _GuideSearchItem(
      name: 'Tuan Tran',
      location: 'Danang, Vietnam',
      reviews: 127,
      image: 'assets/images/Tuan.png',
      avatar: 'assets/images/Tuan Tran 2.png',
      header: 'assets/images/dragon-bridge-03 2.png',
    ),
    _GuideSearchItem(
      name: 'Linh Hana',
      location: 'Danang, Vietnam',
      reviews: 127,
      image: 'assets/images/Emmy.png',
      avatar: 'assets/images/Emmy.png',
      header: 'assets/images/hoguom.png',
    ),
    _GuideSearchItem(
      name: 'Tuan Tran',
      location: 'Danang, Vietnam',
      reviews: 127,
      image: 'assets/images/Tuan.png',
      avatar: 'assets/images/Tuan Tran 2.png',
      header: 'assets/images/dragon-bridge-03 2.png',
    ),
    _GuideSearchItem(
      name: 'Linh Hana',
      location: 'Danang, Vietnam',
      reviews: 127,
      image: 'assets/images/Emmy.png',
      avatar: 'assets/images/Emmy.png',
      header: 'assets/images/hoguom.png',
    ),
  ];

  static const List<_TourSearchItem> _tours = [
    _TourSearchItem(
      title: 'Da Nang - Ba Na - Hoi An',
      date: 'Jan 30, 2020',
      days: '3 days',
      price: '\$400.00',
      likes: 1247,
      image: 'assets/images/Mask Group 4.png',
      liked: false,
    ),
    _TourSearchItem(
      title: 'Melbourne - Sydney',
      date: 'Jan 30, 2020',
      days: '3 days',
      price: '\$600.00',
      likes: 1247,
      image: 'assets/images/Mask Group 5.png',
      liked: true,
    ),
    _TourSearchItem(
      title: 'Hanoi - Ha Long Bay',
      date: 'Jan 30, 2020',
      days: '3 days',
      price: '\$300.00',
      likes: 1247,
      image: 'assets/images/Mask Group 6.png',
      liked: false,
    ),
    _TourSearchItem(
      title: 'Da Nang - Ba Na - Hoi An',
      date: 'Jan 30, 2020',
      days: '3 days',
      price: '\$400.00',
      likes: 1247,
      image: 'assets/images/Mask Group 4.png',
      liked: false,
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Iterable<_GuideSearchItem> get _filteredGuides {
    if (!_filters.showGuides) return const Iterable<_GuideSearchItem>.empty();
    final q = _controller.text.trim();
    return _guides.where((g) {
      final matchesText = q.isEmpty || textMatchesSearch(q, '${g.name} ${g.location}');
      if (!matchesText) return false;
      if (_filters.selectedLanguages.isEmpty) return true;
      return _filters.selectedLanguages.contains('Vietnamese') ||
          _filters.selectedLanguages.contains('English');
    });
  }

  Iterable<_TourSearchItem> get _filteredTours {
    if (!_filters.showTours) return const Iterable<_TourSearchItem>.empty();
    final q = _controller.text.trim();
    return _tours.where((t) {
      final matchesText = q.isEmpty ||
          textMatchesSearch(q, '${t.title} ${t.date} ${t.days} ${t.price}');
      if (!matchesText) return false;
      if (_filters.fee.trim().isEmpty) return true;
      final number = double.tryParse(_filters.fee.trim());
      if (number == null) return true;
      final tourPrice = double.tryParse(t.price.replaceAll('\$', '').replaceAll(',', '')) ?? 0;
      return tourPrice <= number;
    });
  }

  void _submitSearch([String? text]) {
    if (text != null) {
      _controller.text = text;
      _controller.selection = TextSelection.collapsed(offset: text.length);
    }
    setState(() => _showResults = true);
  }

  Future<void> _openFilterSheet() async {
    final result = await showModalBottomSheet<_SearchFilterState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SearchFilterSheet(initial: _filters),
    );
    if (result != null) {
      setState(() {
        _filters = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: _textDark),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _showResults ? _buildResultsBody() : _buildInitialBody(),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: SizedBox(
          height: 26,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.all(Radius.circular(100)),
              ),
              child: SizedBox(width: 135, height: 5),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitialBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: _searchBar(showFilterIcon: false),
        ),
        const SizedBox(height: 22),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Popular destinations',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF555555),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            runSpacing: 10,
            children: _popular
                .map(
                  (p) => GestureDetector(
                    onTap: () => _submitSearch(p),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        p,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildResultsBody() {
    final guides = _filteredGuides.toList();
    final tours = _filteredTours.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _searchBar(showFilterIcon: true),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Guides in Danang',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
              Text(
                'SEE MORE',
                style: TextStyle(
                  color: _primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (guides.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Khong co guide phu hop.'),
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 20,
              children: guides.map(_buildGuideCard).toList(),
            ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'Tours in Danang',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
              Text(
                'SEE MORE',
                style: TextStyle(
                  color: _primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (tours.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Khong co tour phu hop.'),
            )
          else
            ...tours.map(_buildTourCard),
        ],
      ),
    );
  }

  Widget _searchBar({required bool showFilterIcon}) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                Container(width: 1, height: 20, color: _primary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    onSubmitted: (_) => _submitSearch(),
                    onTap: () {
                      if (!_showResults) {
                        setState(() => _showResults = true);
                      }
                    },
                    decoration: InputDecoration(
                      hintText: _showResults ? null : 'Where you want to explore',
                      border: InputBorder.none,
                      isDense: true,
                      hintStyle: const TextStyle(color: Color(0xFF999999), fontSize: 16),
                    ),
                    style: const TextStyle(color: _textDark, fontSize: 16),
                  ),
                ),
                if (_controller.text.trim().isNotEmpty)
                  InkWell(
                    onTap: () {
                      setState(() {
                        _controller.clear();
                      });
                    },
                    child: Container(
                      width: 22,
                      height: 22,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: const BoxDecoration(color: Color(0xFFAFAFAF), shape: BoxShape.circle),
                      child: const Icon(Icons.close, size: 14, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (showFilterIcon) ...[
          const SizedBox(width: 10),
          InkWell(
            onTap: _openFilterSheet,
            child: const Icon(Icons.tune, color: _textDark, size: 22),
          ),
        ],
      ],
    );
  }

  Widget _buildGuideCard(_GuideSearchItem g) {
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - 16 * 2 - 12) / 2,
      child: InkWell(
        onTap: () => GuideProfileScreen.open(
          context,
          name: g.name,
          avatarAsset: g.avatar,
          location: g.location,
          reviewCount: g.reviews,
          headerAsset: g.header,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  Image.asset(
                    g.image,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Row(
                      children: [
                        ...List.generate(
                          g.rating,
                          (_) => const Icon(Icons.star, size: 12, color: Color(0xFFFFC100)),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${g.reviews} Reviews',
                          style: const TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(g.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.location_on, size: 12, color: _primary),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    g.location,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10, color: _primary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTourCard(_TourSearchItem t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 14,
          ),
        ],
      ),
      child: InkWell(
        onTap: () => TourDetailScreen.open(context, TourDetailScreen.figmaSample),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              child: Stack(
                children: [
                  Image.asset(
                    t.image,
                    height: 135,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    left: 16,
                    bottom: 10,
                    child: Row(
                      children: [
                        ...List.generate(
                          5,
                          (_) => const Icon(Icons.star, size: 14, color: Color(0xFFFFC100)),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${t.likes} likes',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 14,
                    top: 12,
                    child: Icon(
                      t.liked ? Icons.favorite : Icons.favorite_border,
                      color: t.liked ? _primary : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: _textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF555555)),
                            const SizedBox(width: 6),
                            Text(t.date, style: const TextStyle(fontSize: 14, color: Color(0xFF555555))),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 14, color: Color(0xFF555555)),
                            const SizedBox(width: 6),
                            Text(t.days, style: const TextStyle(fontSize: 14, color: Color(0xFF555555))),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    t.price,
                    style: const TextStyle(
                      color: _primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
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

class _SearchFilterSheet extends StatefulWidget {
  const _SearchFilterSheet({required this.initial});

  final _SearchFilterState initial;

  @override
  State<_SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<_SearchFilterSheet> {
  static const Color _primary = Color(0xFF00CEA6);
  static const Color _textDark = Color(0xFF121212);

  late bool _showGuides;
  late bool _showTours;
  late Set<String> _languages;
  late TextEditingController _dateCtrl;
  late TextEditingController _feeCtrl;

  @override
  void initState() {
    super.initState();
    _showGuides = widget.initial.showGuides;
    _showTours = widget.initial.showTours;
    _languages = {...widget.initial.selectedLanguages};
    _dateCtrl = TextEditingController(text: widget.initial.dateText);
    _feeCtrl = TextEditingController(text: widget.initial.fee);
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  void _toggleLanguage(String lang) {
    setState(() {
      if (_languages.contains(lang)) {
        _languages.remove(lang);
      } else {
        _languages.add(lang);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 610,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 24)],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 18, color: Color(0xFF333333)),
                  ),
                  const Expanded(
                    child: Text(
                      'Filters',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: _textDark),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _typeButton('Guides', _showGuides, () => setState(() => _showGuides = !_showGuides)),
                  const SizedBox(width: 16),
                  _typeButton('Tours', _showTours, () => setState(() => _showTours = !_showTours)),
                ],
              ),
              const SizedBox(height: 22),
              const Text('Date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              _lineInput(
                controller: _dateCtrl,
                hint: 'mm/dd/yy',
                icon: Icons.calendar_today_outlined,
              ),
              const SizedBox(height: 18),
              const Text('Guide\'s Language', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 12,
                children: [
                  _langChip('Vietnamese'),
                  _langChip('English'),
                  _langChip('Korean'),
                  _langChip('Spanish'),
                  _langChip('French'),
                ],
              ),
              const SizedBox(height: 18),
              const Text('Fee', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              _lineInput(
                controller: _feeCtrl,
                hint: 'Fee',
                icon: Icons.attach_money,
                trailing: '(\$/hour)',
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      _SearchFilterState(
                        showGuides: _showGuides,
                        showTours: _showTours,
                        selectedLanguages: _languages,
                        dateText: _dateCtrl.text.trim(),
                        fee: _feeCtrl.text.trim(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: const Text(
                    'APPLY FILTERS',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeButton(String text, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 83,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? _primary : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: active ? null : Border.all(color: const Color(0xFFDBDBDB)),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.white : _textDark,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _langChip(String lang) {
    final selected = _languages.contains(lang);
    return InkWell(
      onTap: () => _toggleLanguage(lang),
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? _primary : const Color(0xFFDBDBDB)),
          borderRadius: BorderRadius.circular(100),
          color: selected ? _primary.withValues(alpha: 0.08) : Colors.white,
        ),
        child: Text(
          lang,
          style: const TextStyle(fontSize: 16, color: _textDark),
        ),
      ),
    );
  }

  Widget _lineInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? trailing,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: _textDark),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(color: Color(0xFF999999), fontSize: 16),
                  border: InputBorder.none,
                  isDense: true,
                ),
                style: const TextStyle(color: _textDark, fontSize: 16),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: const TextStyle(fontSize: 16, color: _textDark),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(height: 1, color: const Color(0xFFAFAFAF)),
      ],
    );
  }
}
