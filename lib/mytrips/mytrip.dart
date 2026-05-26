import 'package:flutter/material.dart';
import 'package:flutter_application_1_fellow4u_1/widgets/cover_image.dart';
import '../models/trip_plan_model.dart';
import '../services/trip_api_service.dart';
import '../services/api_service.dart';

enum TripCategory {
  current,
  next,
  past,
  wish,
}

String _categoryApiValue(TripCategory category) {
  return switch (category) {
    TripCategory.current => 'current',
    TripCategory.next => 'next',
    TripCategory.past => 'past',
    TripCategory.wish => 'wish',
  };
}

TripCategory _categoryFromApiValue(String value) {
  return switch (value) {
    'current' => TripCategory.current,
    'next' => TripCategory.next,
    'past' => TripCategory.past,
    'wish' => TripCategory.wish,
    _ => TripCategory.current,
  };
}

class CurrentTripsPage extends StatelessWidget {
  const CurrentTripsPage({super.key});

  @override
  Widget build(BuildContext context) => const _TripsPage(
        category: TripCategory.current,
      );
}

class NextTripsPage extends StatelessWidget {
  const NextTripsPage({super.key});

  @override
  Widget build(BuildContext context) => const _TripsPage(
        category: TripCategory.next,
      );
}

class PastTripsPage extends StatelessWidget {
  const PastTripsPage({super.key});

  @override
  Widget build(BuildContext context) => const _TripsPage(
        category: TripCategory.past,
      );
}

class WishTripsPage extends StatelessWidget {
  const WishTripsPage({super.key});

  @override
  Widget build(BuildContext context) => const _TripsPage(
        category: TripCategory.wish,
      );
}

class _TripsPage extends StatefulWidget {
  final TripCategory category;

  const _TripsPage({required this.category});

  @override
  State<_TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<_TripsPage> {
  final TripApiService _tripApiService = TripApiService();
  List<TripPlanModel> _trips = [];
  bool _isLoading = true;
  String? _errorMessage;
  late TripCategory _currentCategory;

  @override
  void initState() {
    super.initState();
    _currentCategory = widget.category;
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final trips = await _tripApiService.fetchTrips(
        category: _categoryApiValue(_currentCategory),
      );
      if (!mounted) return;
      setState(() {
        _trips = trips;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _goToTab(TripCategory category) {
    if (category == _currentCategory) {
      return;
    }
    setState(() {
      _currentCategory = category;
    });
    _loadTrips();
  }

  Future<void> _openCreateTripPage() async {
    final result = await Navigator.push<CreateTripResult>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateTripPage(
          initialCategory: _currentCategory,
        ),
      ),
    );

    if (result == null) {
      return;
    }

    try {
      final createdTrip = await _tripApiService.createTrip(result.trip);
      final createdCategory = _categoryFromApiValue(createdTrip.category);

      if (createdCategory == _currentCategory) {
        await _loadTrips();
        return;
      }

      _goToTab(createdCategory);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tao trip that bai: ${error.toString().replaceFirst('Exception: ', '')}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: ListView(
        children: [
          _buildHeader(),
          const SizedBox(height: 10),
          _TripsTabRow(
            selectedCategory: _currentCategory,
            onTap: _goToTab,
          ),
          const SizedBox(height: 12),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _loadTrips,
                    child: const Text('Thu lai'),
                  ),
                ],
              ),
            )
          else if (_trips.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Chua co tua nao trong muc nay.')),
            )
          else
            ..._trips.map(
              (trip) => TripCard(
                location: trip.location,
                date: trip.date,
                time: '${trip.timeFrom} - ${trip.timeTo}',
                avatar: trip.avatar,
                name: trip.guideName,
                tripName: trip.tripName,
                backgroundImage: trip.imageUrl,
                onTap: () async {
                  final navigator = Navigator.of(context);
                  TripPlanModel tripDetail = trip;
                  if (trip.id != null) {
                    try {
                      tripDetail = await _tripApiService.fetchTripById(trip.id!);
                    } catch (_) {
                      tripDetail = trip;
                    }
                  }
                  if (!mounted) return;
                  final changed = await navigator.push<bool>(
                    MaterialPageRoute(
                      builder: (_) => TripDetailPage(trip: tripDetail),
                    ),
                  );
                  if (changed == true) {
                    await _loadTrips();
                  }
                },
              ),
            ),
          const SizedBox(height: 88),
        ],
      ),
      floatingActionButton: SizedBox(
        width: 60,
        height: 60,
        child: FloatingActionButton(
          onPressed: _openCreateTripPage,
          backgroundColor: const Color(0xFF00CEA6),
          shape: const CircleBorder(),
          elevation: 8,
          child: const Icon(Icons.add, size: 28, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

Widget _buildHeader() {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      _buildBackgroundImage('assets/images/Mask Group.png', 200),
      const Positioned(
        top: 20,
        left: 16,
        child: Text(
          'My Trips',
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
    ],
  );
}

Widget _buildBackgroundImage(String imageUrl, double height) {
  return SizedBox(
    width: double.infinity,
    height: height,
    child: CoverImage(
      src: imageUrl,
      fit: BoxFit.cover,
    ),
  );
}

Widget _buildWeatherInfo() {
  return const Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(
        'Da Nang',
        style: TextStyle(color: Colors.white, fontSize: 16),
      ),
      SizedBox(height: 5),
      Row(
        children: [
          Icon(Icons.cloud, color: Colors.white, size: 20),
          SizedBox(width: 5),
          Text('26°C', style: TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    ],
  );
}

class _TripsTabRow extends StatelessWidget {
  final TripCategory selectedCategory;
  final ValueChanged<TripCategory> onTap;

  const _TripsTabRow({
    required this.selectedCategory,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: TripCategory.values
              .map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => onTap(category),
                    borderRadius: BorderRadius.circular(20),
                    child: TripTab(
                      text: _categoryLabel(category),
                      isSelected: selectedCategory == category,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

String _categoryLabel(TripCategory category) {
  return switch (category) {
    TripCategory.current => 'Current Trips',
    TripCategory.next => 'Next Trips',
    TripCategory.past => 'Past Trips',
    TripCategory.wish => 'Wish Trips',
  };
}

class CreateTripResult {
  final TripPlanModel trip;

  const CreateTripResult({
    required this.trip,
  });
}

class CreateTripPage extends StatefulWidget {
  final TripCategory initialCategory;

  const CreateTripPage({
    super.key,
    required this.initialCategory,
  });

  @override
  State<CreateTripPage> createState() => _CreateTripPageState();
}

class _CreateTripPageState extends State<CreateTripPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  final _tripNameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(text: 'Danang, Vietnam');
  final _dateCtrl = TextEditingController(text: 'mm/dd/yy');
  final _fromTimeCtrl = TextEditingController(text: 'From');
  final _toTimeCtrl = TextEditingController(text: 'To');
  final _feeCtrl = TextEditingController(text: 'Fee');
  final _languageCtrl = TextEditingController(text: 'Korean, English');
  final _guideCtrl = TextEditingController(text: 'Emmy');
  final _avatarCtrl = TextEditingController(text: 'assets/images/Emmy 2.png');
  int _travelers = 1;
  late TripCategory _selectedCategory;
  final Set<String> _selectedAttractions = {};
  bool _isLoadingAttractions = true;
  String? _attractionError;

  static const Map<String, String> _fallbackAttractionAssets = {
    'Dragon Bridge': 'assets/images/dragon-bridge-03 2.png',
    'Cham Museum': 'assets/images/vanmieu.png',
    'My Khe Beach': 'assets/images/Mask Group 3.png',
  };
  Map<String, String> _attractionAssets = Map<String, String>.from(_fallbackAttractionAssets);

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _loadAttractionsFromTours();
  }

  @override
  void dispose() {
    _tripNameCtrl.dispose();
    _locationCtrl.dispose();
    _dateCtrl.dispose();
    _fromTimeCtrl.dispose();
    _toTimeCtrl.dispose();
    _feeCtrl.dispose();
    _languageCtrl.dispose();
    _guideCtrl.dispose();
    _avatarCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final backgroundImage = _selectedAttractions.isEmpty
        ? 'assets/images/hoguom.png'
        : (_attractionAssets[_selectedAttractions.first] ?? 'assets/images/hoguom.png');

    Navigator.pop(
      context,
      CreateTripResult(
        trip: TripPlanModel(
          location: _locationCtrl.text.trim(),
          date: _dateCtrl.text.trim(),
          timeFrom: _fromTimeCtrl.text.trim(),
          timeTo: _toTimeCtrl.text.trim(),
          travelers: _travelers,
          fee: _feeCtrl.text.trim(),
          language: _languageCtrl.text.trim(),
          avatar: _avatarCtrl.text.trim(),
          guideName: _guideCtrl.text.trim(),
          tripName: _tripNameCtrl.text.trim(),
          imageUrl: backgroundImage,
          attractions: _selectedAttractions.toList(),
          category: _categoryApiValue(_selectedCategory),
        ),
      ),
    );
  }

  Future<void> _loadAttractionsFromTours() async {
    setState(() {
      _isLoadingAttractions = true;
      _attractionError = null;
    });
    try {
      final tours = await _apiService.fetchTours();
      if (!mounted) return;
      final mapped = <String, String>{};
      for (final tour in tours) {
        if (tour.title.trim().isNotEmpty && tour.imageUrl.trim().isNotEmpty) {
          mapped[tour.title.trim()] = tour.imageUrl.trim();
        }
      }
      if (mapped.isEmpty) {
        mapped.addAll(_fallbackAttractionAssets);
      }
      setState(() {
        _attractionAssets = mapped;
        _selectedAttractions
          ..clear()
          ..add(mapped.keys.first);
        _isLoadingAttractions = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _attractionAssets = Map<String, String>.from(_fallbackAttractionAssets);
        _selectedAttractions
          ..clear()
          ..addAll(_fallbackAttractionAssets.keys.take(1));
        _isLoadingAttractions = false;
        _attractionError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 56,
              color: Colors.white.withValues(alpha: 0.92),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF121212)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Create New Trip',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF121212),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CreateTripField(
                        label: 'Trip name',
                        controller: _tripNameCtrl,
                        hintText: 'Imperial City Tour',
                      ),
                      _CreateTripField(
                        label: 'Where you want to explore',
                        controller: _locationCtrl,
                        hintText: 'Danang, Vietnam',
                      ),
                      _CreateTripField(
                        label: 'Date',
                        controller: _dateCtrl,
                        hintText: 'mm/dd/yy',
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _CreateTripField(
                              label: 'Time',
                              controller: _fromTimeCtrl,
                              hintText: 'From',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _CreateTripField(
                              label: '',
                              controller: _toTimeCtrl,
                              hintText: 'To',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Number of travelers',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF121212),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _CounterButton(
                            icon: Icons.remove,
                            onTap: () {
                              if (_travelers > 1) {
                                setState(() => _travelers -= 1);
                              }
                            },
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                '$_travelers',
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                          _CounterButton(
                            icon: Icons.add,
                            onTap: () => setState(() => _travelers += 1),
                          ),
                        ],
                      ),
                      _CreateTripField(
                        label: 'Fee',
                        controller: _feeCtrl,
                        hintText: 'Fee',
                      ),
                      _CreateTripField(
                        label: 'Guide\'s Language',
                        controller: _languageCtrl,
                        hintText: 'Korean, English',
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<TripCategory>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Them vao tab',
                        ),
                        items: TripCategory.values
                            .map(
                              (category) => DropdownMenuItem(
                                value: category,
                                child: Text(_categoryLabel(category)),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedCategory = value);
                          }
                        },
                      ),
                      _CreateTripField(
                        label: 'Guide name',
                        controller: _guideCtrl,
                        hintText: 'Emmy',
                      ),
                      _CreateTripField(
                        label: 'Avatar path',
                        controller: _avatarCtrl,
                        hintText: 'assets/images/Emmy 2.png',
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Attractions',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF121212),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_isLoadingAttractions)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else ...[
                        if (_attractionError != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'Khong tai duoc tours moi nhat, dang dung du lieu mac dinh.',
                              style: TextStyle(
                                color: Colors.orange.shade700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _attractionAssets.entries.map((entry) {
                            final checked = _selectedAttractions.contains(entry.key);
                            return _AttractionCard(
                              title: entry.key,
                              imagePath: entry.value,
                              checked: checked,
                              onTap: () {
                                setState(() {
                                  if (checked) {
                                    _selectedAttractions.remove(entry.key);
                                  } else {
                                    _selectedAttractions.add(entry.key);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00CEA6),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'DONE',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: Container(
                          width: 135,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(100),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateTripField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;

  const _CreateTripField({
    required this.label,
    required this.hintText,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Vui long nhap $label';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label.isEmpty ? null : label,
          hintText: hintText,
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFAFAFAF)),
          ),
        ),
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CounterButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 30,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          icon: Icon(icon, color: const Color(0xFF00CEA6), size: 18),
          onPressed: onTap,
        ),
      ),
    );
  }
}

class _AttractionCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final bool checked;
  final VoidCallback onTap;

  const _AttractionCard({
    required this.title,
    required this.imagePath,
    required this.checked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              width: 142,
              height: 92,
              child: CoverImage(src: imagePath),
            ),
          ),
          Container(
            width: 142,
            height: 92,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              color: Colors.black.withValues(alpha: 0.18),
            ),
          ),
          Positioned(
            left: 10,
            bottom: 8,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Positioned(
            right: 8,
            top: 8,
            child: Icon(
              checked ? Icons.check_circle : Icons.radio_button_unchecked,
              color: checked
                  ? const Color(0xFF00CEA6)
                  : const Color(0xFF121212).withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}

class TripTab extends StatelessWidget {
  final String text;
  final bool isSelected;

  const TripTab({
    super.key,
    required this.text,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 18),
      decoration: BoxDecoration(
        color: isSelected ? Colors.teal : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

class TripCard extends StatelessWidget {
  final String location;
  final String date;
  final String time;
  final String avatar;
  final String name;
  final String tripName;
  final String backgroundImage;
  final VoidCallback? onTap;

  const TripCard({
    super.key,
    required this.location,
    required this.date,
    required this.time,
    required this.avatar,
    required this.name,
    required this.tripName,
    required this.backgroundImage,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                  child: CoverImage(
                    src: backgroundImage,
                    fit: BoxFit.cover,
                    height: 150,
                    width: double.infinity,
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.teal),
                      const SizedBox(width: 5),
                      Text(
                        location,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  top: 10,
                  right: 10,
                  child: Icon(Icons.more_vert, color: Colors.white),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                tripName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 15,
                        child: ClipOval(
                          child: CoverImage(
                            src: avatar,
                            width: 30,
                            height: 30,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(name),
                    ],
                  ),
                  Text('$date | $time'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TripDetailPage extends StatefulWidget {
  final TripPlanModel trip;

  const TripDetailPage({super.key, required this.trip});

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

enum _TripDetailVariant {
  currentDetail,
  nextWaitingDetail,
  nextOffersDetail,
  nextConfirmedPayDetail,
}

class _TripDetailPageState extends State<TripDetailPage> {
  final TripApiService _tripApiService = TripApiService();
  late TripPlanModel _trip;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _trip = widget.trip;
  }

  Future<void> _handlePay() async {
    if (_trip.id == null) return;
    setState(() => _isSubmitting = true);
    try {
      _trip = await _tripApiService.payTrip(_trip.id!, percent: 50);
      setState(() {});
      _showTopToast('Payment updated successfully');
    } catch (error) {
      _showTopToast('Payment failed: $error', isError: true);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleMarkFinished() async {
    if (_trip.id == null) return;
    setState(() => _isSubmitting = true);
    try {
      _trip = await _tripApiService.markFinished(_trip.id!);
      if (!mounted) return;
      _showTopToast('Trip marked as finished');
      Navigator.pop(context, true);
    } catch (error) {
      _showTopToast('Update failed: $error', isError: true);
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleDelete() async {
    if (_trip.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          width: 343,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Delete This Trip',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF121212),
                ),
              ),
              const SizedBox(height: 8),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Are you sure you want to delete this trip?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Color(0xFF555555)),
                ),
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFE8E8E8)),
              SizedBox(
                height: 50,
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: Color(0xFF00CEA6),
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    const VerticalDivider(width: 1, color: Color(0xFFE8E8E8)),
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text(
                          'Delete',
                          style: TextStyle(
                            color: Color(0xFF00CEA6),
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true) return;

    setState(() => _isSubmitting = true);
    try {
      await _tripApiService.deleteTrip(_trip.id!);
      if (!mounted) return;
      _showTopToast('Trip deleted');
      Navigator.pop(context, true);
    } catch (error) {
      _showTopToast('Delete failed: $error', isError: true);
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleChooseOffer(int index) async {
    if (_trip.id == null) return;
    setState(() => _isSubmitting = true);
    try {
      _trip = await _tripApiService.chooseOffer(_trip.id!, index);
      _showTopToast('Offer selected');
      setState(() => _isSubmitting = false);
    } catch (error) {
      _showTopToast('Choose offer failed: $error', isError: true);
      setState(() => _isSubmitting = false);
    }
  }

  void _showTopToast(String message, {bool isError = false}) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).size.height - 120,
        ),
        backgroundColor:
            isError ? const Color(0xFFD32F2F) : const Color(0xFF7CB342),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String get _statusLabel {
    switch (_trip.status) {
      case 'offers':
        return 'Offers';
      case 'confirmed':
        return 'Confirmed';
      case 'finished':
        return 'Finished';
      default:
        return 'Waiting';
    }
  }

  Color get _statusColor {
    switch (_trip.status) {
      case 'offers':
        return const Color(0xFF00CEA6);
      case 'confirmed':
        return const Color(0xFF7CB342);
      case 'finished':
        return const Color(0xFF333333);
      default:
        return const Color(0xFF777777);
    }
  }

  _TripDetailVariant get _variant {
    final isNext = _trip.category == 'next';
    if (isNext && _trip.status == 'waiting') {
      return _TripDetailVariant.nextWaitingDetail;
    }
    if (isNext && _trip.status == 'offers') {
      return _TripDetailVariant.nextOffersDetail;
    }
    if (isNext && (_trip.status == 'confirmed' || _trip.paidPercent > 0)) {
      return _TripDetailVariant.nextConfirmedPayDetail;
    }
    return _TripDetailVariant.currentDetail;
  }

  Future<void> _openMoreActions() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.edit_outlined),
                        title: const Text('Edit This Trip'),
                        onTap: () => Navigator.pop(ctx, 'edit'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.delete_outline),
                        title: const Text('Delete This Trip'),
                        onTap: () => Navigator.pop(ctx, 'delete'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    title: const Center(
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFF00CEA6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    onTap: () => Navigator.pop(ctx, 'cancel'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (action == 'delete') {
      await _handleDelete();
    } else if (action == 'edit') {
      await _openEditTripDialog();
    }
  }

  Future<void> _openEditTripDialog() async {
    final tripNameCtrl = TextEditingController(text: _trip.tripName);
    final locationCtrl = TextEditingController(text: _trip.location);
    final dateCtrl = TextEditingController(text: _trip.date);
    final fromCtrl = TextEditingController(text: _trip.timeFrom);
    final toCtrl = TextEditingController(text: _trip.timeTo);
    final feeCtrl = TextEditingController(text: _trip.fee);
    final travelersCtrl =
        TextEditingController(text: _trip.travelers.toString());
    final languageCtrl = TextEditingController(text: _trip.language);
    final guideCtrl = TextEditingController(text: _trip.guideName);
    final avatarCtrl = TextEditingController(text: _trip.avatar);
    final imageCtrl = TextEditingController(text: _trip.imageUrl);
    final attractionCtrl = TextEditingController(text: _trip.attractions.join(', '));

    String selectedCategory = _trip.category;
    final categoryOptions = ['current', 'next', 'past', 'wish'];

    final save = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Trip'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: tripNameCtrl, decoration: const InputDecoration(labelText: 'Trip name')),
                    TextField(controller: locationCtrl, decoration: const InputDecoration(labelText: 'Location')),
                    TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Date')),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: fromCtrl,
                            decoration: const InputDecoration(labelText: 'From'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: toCtrl,
                            decoration: const InputDecoration(labelText: 'To'),
                          ),
                        ),
                      ],
                    ),
                    TextField(
                      controller: travelersCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Travelers'),
                    ),
                    TextField(controller: feeCtrl, decoration: const InputDecoration(labelText: 'Fee')),
                    TextField(controller: languageCtrl, decoration: const InputDecoration(labelText: 'Language')),
                    TextField(controller: guideCtrl, decoration: const InputDecoration(labelText: 'Guide name')),
                    TextField(controller: avatarCtrl, decoration: const InputDecoration(labelText: 'Avatar')),
                    TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'Image URL')),
                    TextField(
                      controller: attractionCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Attractions (comma separated)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      items: categoryOptions
                          .map((item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedCategory = value);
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
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (save != true || _trip.id == null) return;

    setState(() => _isSubmitting = true);
    try {
      final travelers = int.tryParse(travelersCtrl.text.trim()) ?? _trip.travelers;
      final attractions = attractionCtrl.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();

      _trip = await _tripApiService.updateTrip(
        _trip.id!,
        tripName: tripNameCtrl.text.trim(),
        location: locationCtrl.text.trim(),
        date: dateCtrl.text.trim(),
        timeFrom: fromCtrl.text.trim(),
        timeTo: toCtrl.text.trim(),
        travelers: travelers,
        fee: feeCtrl.text.trim(),
        language: languageCtrl.text.trim(),
        guideName: guideCtrl.text.trim(),
        avatar: avatarCtrl.text.trim(),
        imageUrl: imageCtrl.text.trim(),
        attractions: attractions,
        category: selectedCategory,
      );
      if (!mounted) return;
      _showTopToast('Trip updated successfully');
      setState(() {});
      Navigator.pop(context, true);
    } catch (error) {
      _showTopToast('Update failed: $error', isError: true);
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _trip.fee;
    final upfront =
        ((double.tryParse(_trip.fee) ?? 0) * 0.5).toStringAsFixed(2);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text('Trip Detail'),
        backgroundColor: Colors.white.withValues(alpha: 0.92),
        foregroundColor: const Color(0xFF121212),
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz),
            onPressed: _isSubmitting ? null : _openMoreActions,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_variant != _TripDetailVariant.currentDetail)
              _buildStepHeader(),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(color: Color(0x1A000000), blurRadius: 14)
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(10)),
                        child: CoverImage(
                          src: _trip.imageUrl,
                          width: double.infinity,
                          height: 135,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        left: 12,
                        bottom: 10,
                        child: Row(
                          children: [
                            const Icon(Icons.location_pin, color: Colors.white),
                            Text(
                              _trip.location,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: _statusBadge(),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _trip.tripName,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        _detailRow('Date', _trip.date),
                        _detailRow(
                            'Time', '${_trip.timeFrom} - ${_trip.timeTo}'),
                        _detailRow('Guide', _trip.guideName),
                        _detailRow(
                            'Number of Travelers', _trip.travelers.toString()),
                        _detailRow('Attractions', _trip.attractions.join(', ')),
                        const Divider(
                            height: 24, thickness: 4, color: Color(0xFFF5F5F5)),
                        _detailRow('Fee', '\$$total'),
                        if (_trip.paidPercent > 0) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Paid ${_trip.paidPercent}% - upfront: \$$upfront',
                            style: const TextStyle(
                              color: Color(0xFF777777),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildVariantBlock(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          _showTopToast('Open chat with guide');
                        },
                  icon: const Icon(Icons.chat_bubble_outline,
                      color: Color(0xFF00CEA6)),
                  label: const Text(
                    'Chat',
                    style: TextStyle(color: Color(0xFF00CEA6)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : _trip.status == 'confirmed' && _trip.category != 'past'
                          ? _handleMarkFinished
                          : _trip.category == 'next' && _trip.paidPercent < 50
                              ? _handlePay
                              : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00CEA6),
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    _trip.status == 'confirmed' && _trip.category != 'past'
                        ? 'Mark Finished'
                        : 'Check Out',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFF555555)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepHeader() {
    final isPreview = _trip.status == 'confirmed' || _trip.status == 'finished';
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _stepDot(active: true),
            SizedBox(
              width: 115,
              child: Divider(
                color: isPreview
                    ? const Color(0xFF00CEA6)
                    : const Color(0xFFAFAFAF),
                thickness: 1,
              ),
            ),
            _stepDot(active: isPreview),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              'Payment Method',
              style: TextStyle(
                color: const Color(0xFF00CEA6),
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              'Preview & Check out',
              style: TextStyle(
                color: isPreview
                    ? const Color(0xFF00CEA6)
                    : const Color(0xFF999999),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVariantBlock() {
    switch (_variant) {
      case _TripDetailVariant.currentDetail:
        return _buildCurrentDetailBlock();
      case _TripDetailVariant.nextWaitingDetail:
        return _buildWaitingBlock();
      case _TripDetailVariant.nextOffersDetail:
        return _buildOffersBlock();
      case _TripDetailVariant.nextConfirmedPayDetail:
        return _buildConfirmedBlock();
    }
  }

  Widget _buildCurrentDetailBlock() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Trip - Detail',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          const Text(
            'Trip is in progress. You can chat with the guide or mark it finished.',
            style: TextStyle(color: Color(0xFF777777)),
          ),
          const SizedBox(height: 8),
          if (_trip.paidPercent > 0)
            Text(
              'Paid ${_trip.paidPercent}%',
              style: const TextStyle(color: Color(0xFF777777)),
            ),
        ],
      ),
    );
  }

  Widget _stepDot({required bool active}) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: active ? const Color(0xFF00BC97) : const Color(0xFF999999),
        shape: BoxShape.circle,
        border: Border.all(
          color: active ? const Color(0x4D00CEA6) : const Color(0x4D999999),
          width: 6,
        ),
      ),
    );
  }

  Widget _statusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _statusColor.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        _statusLabel,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildWaitingBlock() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
      ),
      child: const Text(
        'Please wait a minute for your Guide to confirm.',
        style: TextStyle(color: Color(0xFF777777), fontSize: 14),
      ),
    );
  }

  Widget _buildOffersBlock() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Offers',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          ..._trip.offers.asMap().entries.map(
                (entry) => _offerTile(
                  offer: entry.value,
                  onChoose: _isSubmitting
                      ? null
                      : () => _handleChooseOffer(entry.key),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildConfirmedBlock() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Total',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(
                '\$${_trip.fee}',
                style: const TextStyle(
                  color: Color(0xFF00CEA6),
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (_trip.paidPercent > 0)
            Text(
              'Paid ${_trip.paidPercent}%',
              style: const TextStyle(color: Color(0xFF777777)),
            ),
          const SizedBox(height: 10),
          if (_trip.status == 'finished')
            const Text(
              'Trip is finished. Great job!',
              style: TextStyle(color: Color(0xFF777777)),
            ),
        ],
      ),
    );
  }

  Widget _offerTile({
    required TripOfferModel offer,
    required VoidCallback? onChoose,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE8E8E8)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            child: ClipOval(
              child: CoverImage(
                src: offer.avatar,
                width: 40,
                height: 40,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(offer.guideName,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  '${offer.rating}★ • ${offer.reviews} reviews',
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF999999)),
                ),
                Text(offer.note, style: const TextStyle(fontSize: 13)),
                Text(
                  'Offer fee: \$${offer.feePerHour}/hour',
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF00CEA6)),
                ),
              ],
            ),
          ),
          offer.selected
              ? const Chip(
                  label: Text(
                    'Chosen',
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Color(0xFF7CB342),
                )
              : TextButton(
                  onPressed: onChoose,
                  child: const Text('Choose'),
                ),
        ],
      ),
    );
  }
}
