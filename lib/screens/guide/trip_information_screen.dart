import 'package:flutter/material.dart';

import 'add_new_places_screen.dart';

/// "Trip Information" — form + attractions grid (Figma Choose Guide).
class TripInformationScreen extends StatefulWidget {
  const TripInformationScreen({
    super.key,
    required this.guideName,
    this.initialCity = 'Danang',
  });

  final String guideName;
  final String initialCity;

  static const Color primary = Color(0xFF00CEA6);
  static const Color textDark = Color(0xFF121212);
  static const Color borderLine = Color(0xFFAFAFAF);
  static const Color placeholder = Color(0xFF999999);

  @override
  State<TripInformationScreen> createState() => _TripInformationScreenState();
}

class _TripAttraction {
  _TripAttraction({
    required this.id,
    required this.title,
    required this.imageAsset,
    required this.selected,
    this.isAddSlot = false,
  });

  final String id;
  final String title;
  final String imageAsset;
  bool selected;
  final bool isAddSlot;
}

class _TripInformationScreenState extends State<TripInformationScreen> {
  DateTime? _date;
  TimeOfDay? _timeFrom;
  TimeOfDay? _timeTo;
  late String _city;
  int _travelers = 1;

  late List<_TripAttraction> _attractions;

  @override
  void initState() {
    super.initState();
    _city = widget.initialCity;
    _attractions = [
      _TripAttraction(
        id: '_add',
        title: 'Add New',
        imageAsset: '',
        selected: false,
        isAddSlot: true,
      ),
      _TripAttraction(
        id: 'dragon',
        title: 'Dragon Bridge',
        imageAsset: 'assets/images/dragon-bridge-03 2.png',
        selected: true,
      ),
      _TripAttraction(
        id: 'museum',
        title: 'Cham Museum',
        imageAsset: 'assets/images/Mask Group 5.png',
        selected: false,
      ),
      _TripAttraction(
        id: 'mykhe',
        title: 'My Khe Beach',
        imageAsset: 'assets/images/Mask Group 6.png',
        selected: true,
      ),
    ];
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime(bool isFrom) async {
    final initial = isFrom ? _timeFrom : _timeTo;
    final t = await showTimePicker(
      context: context,
      initialTime: initial ?? TimeOfDay.now(),
    );
    if (t == null) return;
    setState(() {
      if (isFrom) {
        _timeFrom = t;
      } else {
        _timeTo = t;
      }
    });
  }

  Future<void> _openAddPlaces() async {
    final result = await Navigator.of(context).push<List<SelectedAttractionPlace>>(
      MaterialPageRoute(
        builder: (_) => const AddNewPlacesScreen(),
      ),
    );
    if (result == null || result.isEmpty) return;
    setState(() {
      for (final p in result) {
        final id = 'custom_${p.title.hashCode}';
        if (_attractions.any((a) => a.id == id || a.title == p.title)) continue;
        _attractions.add(
          _TripAttraction(
            id: id,
            title: p.title,
            imageAsset: p.imageAsset,
            selected: true,
          ),
        );
      }
    });
  }

  String _fmtDate() {
    if (_date == null) return 'mm/dd/yy';
    final m = _date!.month.toString().padLeft(2, '0');
    final d = _date!.day.toString().padLeft(2, '0');
    final y = (_date!.year % 100).toString().padLeft(2, '0');
    return '$m/$d/$y';
  }

  String _fmtTime(TimeOfDay? t) {
    if (t == null) return '';
    final h24 = t.hour;
    final m = t.minute.toString().padLeft(2, '0');
    final ap = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return '$h12:$m $ap';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: TripInformationScreen.textDark),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Trip Information',
          style: TextStyle(
            color: TripInformationScreen.textDark,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Date'),
                  const SizedBox(height: 8),
                  _underlineRow(
                    onTap: _pickDate,
                    leading: const Icon(Icons.calendar_today_outlined,
                        size: 18, color: TripInformationScreen.textDark),
                    child: Text(
                      _fmtDate(),
                      style: TextStyle(
                        fontSize: 16,
                        color: _date == null
                            ? TripInformationScreen.placeholder
                            : TripInformationScreen.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _label('Time'),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _underlineRow(
                          onTap: () => _pickTime(true),
                          leading: const Icon(Icons.access_time,
                              size: 18, color: TripInformationScreen.textDark),
                          child: Text(
                            _timeFrom == null ? 'From' : _fmtTime(_timeFrom),
                            style: TextStyle(
                              fontSize: 16,
                              color: _timeFrom == null
                                  ? TripInformationScreen.placeholder
                                  : TripInformationScreen.textDark,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _underlineRow(
                          onTap: () => _pickTime(false),
                          leading: const Icon(Icons.access_time,
                              size: 18, color: TripInformationScreen.textDark),
                          child: Text(
                            _timeTo == null ? 'To' : _fmtTime(_timeTo),
                            style: TextStyle(
                              fontSize: 16,
                              color: _timeTo == null
                                  ? TripInformationScreen.placeholder
                                  : TripInformationScreen.textDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _label('City'),
                  const SizedBox(height: 8),
                  _underlineRow(
                    onTap: () async {
                      final c = await _showCityDialog();
                      if (c != null && c.isNotEmpty) setState(() => _city = c);
                    },
                    leading: const Icon(Icons.location_on_outlined,
                        size: 18, color: TripInformationScreen.textDark),
                    child: Text(
                      _city,
                      style: const TextStyle(
                        fontSize: 16,
                        color: TripInformationScreen.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _label('Number of travelers'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _counterBtn(Icons.keyboard_arrow_down, () {
                        if (_travelers > 1) {
                          setState(() => _travelers--);
                        }
                      }),
                      const SizedBox(width: 24),
                      Text(
                        '$_travelers',
                        style: const TextStyle(
                          fontSize: 16,
                          color: TripInformationScreen.textDark,
                        ),
                      ),
                      const SizedBox(width: 24),
                      _counterBtn(Icons.keyboard_arrow_up, () {
                        if (_travelers < 99) {
                          setState(() => _travelers++);
                        }
                      }),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _label('Attractions'),
                  const SizedBox(height: 12),
                  _buildAttractionGrid(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Material(
              elevation: 8,
              shadowColor: TripInformationScreen.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
              child: InkWell(
                onTap: _onDone,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: TripInformationScreen.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'DONE',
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
          _buildHomeIndicator(),
        ],
      ),
    );
  }

  void _onDone() {
    final names = _attractions
        .where((a) => !a.isAddSlot && a.selected)
        .map((a) => a.title)
        .join(', ');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã lưu chuyến với ${widget.guideName} — điểm: $names',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<String?> _showCityDialog() async {
    final ctrl = TextEditingController(text: _city);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('City'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'Danang'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: TripInformationScreen.textDark,
      ),
    );
  }

  Widget _underlineRow({
    required Widget child,
    required Widget leading,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              leading,
              const SizedBox(width: 8),
              Expanded(child: child),
            ],
          ),
          const SizedBox(height: 8),
          Container(height: 1, color: TripInformationScreen.borderLine),
        ],
      ),
    );
  }

  Widget _counterBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: const Color(0xFFF5F5F5),
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: 40,
          height: 30,
          child: Icon(icon, color: TripInformationScreen.primary, size: 20),
        ),
      ),
    );
  }

  Widget _buildAttractionGrid() {
    final w = MediaQuery.sizeOf(context).width - 48;
    final cellW = (w - 12) / 2;
    const cellH = 92.0;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _attractions.map((a) {
        if (a.isAddSlot) {
          return InkWell(
            onTap: _openAddPlaces,
            child: Container(
              width: cellW,
              height: cellH,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFF5F5F5)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, color: TripInformationScreen.primary, size: 28),
                  const SizedBox(height: 4),
                  const Text(
                    'Add New',
                    style: TextStyle(
                      color: TripInformationScreen.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return GestureDetector(
          onTap: () => setState(() => a.selected = !a.selected),
          child: SizedBox(
            width: cellW,
            height: cellH,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    a.imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: Colors.grey.shade300),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.black.withValues(alpha: 0.15),
                  ),
                ),
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: Text(
                    a.title,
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
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: a.selected
                          ? TripInformationScreen.primary
                          : const Color(0xFF121212).withValues(alpha: 0.3),
                      shape: BoxShape.circle,
                    ),
                    child: a.selected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHomeIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
