import 'package:flutter/material.dart';

/// Data returned when user finishes picking places.
class SelectedAttractionPlace {
  const SelectedAttractionPlace({
    required this.title,
    required this.imageAsset,
  });
  final String title;
  final String imageAsset;
}

/// "Add New Places" / "New Attractions" — search + suggestions + added cards.
/// Combines Figma screens "Add New Places" and "Add New Places-Add".
class AddNewPlacesScreen extends StatefulWidget {
  const AddNewPlacesScreen({super.key});

  static const Color primary = Color(0xFF00CEA6);

  @override
  State<AddNewPlacesScreen> createState() => _AddNewPlacesScreenState();
}

class _AddNewPlacesScreenState extends State<AddNewPlacesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  /// Static catalog (demo) — filter by query like "Cong".
  static const List<({String title, String asset})> _catalog = [
    (title: 'Cong Coffee', asset: 'assets/images/dragon-bridge-03 2.png'),
    (title: 'Cong Hoa Market', asset: 'assets/images/Mask Group 1.png'),
    (title: 'Cong Cho', asset: 'assets/images/Mask Group 2.png'),
    (title: 'Cong Church', asset: 'assets/images/Mask Group 3.png'),
  ];

  final List<SelectedAttractionPlace> _added = [];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<({String title, String asset})> get _filtered {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return [];
    return _catalog
        .where((e) => e.title.toLowerCase().contains(q))
        .toList(growable: false);
  }

  void _addPlace(String title, String asset) {
    if (_added.any((e) => e.title == title)) return;
    setState(() {
      _added.add(SelectedAttractionPlace(title: title, imageAsset: asset));
      _searchCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF121212)),
          onPressed: () => Navigator.of(context).pop<List<SelectedAttractionPlace>>(_added),
        ),
        title: const Text(
          'New Attractions',
          style: TextStyle(
            color: Color(0xFF121212),
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop<List<SelectedAttractionPlace>>(_added),
            child: const Text(
              'DONE',
              style: TextStyle(
                color: AddNewPlacesScreen.primary,
                fontSize: 17,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Material(
              elevation: 4,
              shadowColor: Colors.black26,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: _searchCtrl.text.isEmpty
                              ? 'Type a Place'
                              : null,
                          hintStyle: const TextStyle(color: Color(0xFF999999)),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF121212),
                        ),
                      ),
                    ),
                    if (_searchCtrl.text.trim().isNotEmpty)
                      Container(
                        width: 1,
                        height: 20,
                        color: AddNewPlacesScreen.primary,
                      ),
                    const SizedBox(width: 8),
                    Material(
                      color: _searchCtrl.text.trim().isNotEmpty
                          ? AddNewPlacesScreen.primary
                          : const Color(0xFFDBDBDB),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: _searchCtrl.text.trim().isEmpty
                            ? null
                            : () {
                                _addPlace(
                                  _searchCtrl.text.trim(),
                                  'assets/images/Mask Group 4.png',
                                );
                              },
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.add, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_filtered.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBF9FF),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _filtered
                      .map(
                        (e) => InkWell(
                          onTap: () => _addPlace(e.title, e.asset),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              e.title,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.38,
                                color: Color(0xFF121212),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _added.map(_buildPlaceCard).toList(),
              ),
            ),
          ),
          _buildHomeIndicator(),
        ],
      ),
    );
  }

  Widget _buildPlaceCard(SelectedAttractionPlace p) {
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - 16 * 2 - 12) / 2,
      height: 92,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.asset(
              p.imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.grey.shade300),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              color: Colors.black.withValues(alpha: 0.25),
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Text(
              p.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () => setState(() {
                _added.removeWhere((x) => x.title == p.title);
              }),
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: AddNewPlacesScreen.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeIndicator() {
    return Padding(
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
    );
  }
}
