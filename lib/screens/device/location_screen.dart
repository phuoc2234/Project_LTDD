import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/location_service.dart';

/// Geolocation screen showing current GPS position (requirement 07).
/// Uses Stream for real-time position updates (requirement 01).
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final LocationService _locationService = LocationService();

  Position? _currentPosition;
  String? _currentAddress;
  bool _isLoading = false;
  bool _isTracking = false;
  String? _errorMessage;
  StreamSubscription<Position>? _positionSub;
  final List<Position> _positionHistory = [];

  @override
  void dispose() {
    _positionSub?.cancel();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final position = await _locationService.getCurrentPosition();
      final address = await _locationService.getAddressFromPosition(position);
      setState(() {
        _currentPosition = position;
        _currentAddress = address;
        _positionHistory.add(position);
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _toggleTracking() {
    if (_isTracking) {
      _positionSub?.cancel();
      setState(() => _isTracking = false);
    } else {
      setState(() {
        _isTracking = true;
        _errorMessage = null;
      });
      _positionSub = _locationService.positionStream().listen(
        (position) async {
          final address =
              await _locationService.getAddressFromPosition(position);
          setState(() {
            _currentPosition = position;
            _currentAddress = address;
            _positionHistory.add(position);
          });
        },
        onError: (e) {
          setState(() {
            _errorMessage = 'Lỗi theo dõi vị trí: $e';
            _isTracking = false;
          });
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vị trí GPS'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _getCurrentLocation,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child:
                                CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.my_location),
                    label: const Text('Lấy vị trí'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleTracking,
                    icon: Icon(_isTracking ? Icons.stop : Icons.play_arrow),
                    label:
                        Text(_isTracking ? 'Dừng theo dõi' : 'Theo dõi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _isTracking ? Colors.red : Colors.teal.shade300,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Error
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_errorMessage!,
                    style: const TextStyle(color: Colors.red)),
              ),

            // Current position card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Colors.teal, size: 28),
                        const SizedBox(width: 8),
                        const Text('Vị trí hiện tại',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        if (_isTracking)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text('LIVE',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 10)),
                          ),
                      ],
                    ),
                    const Divider(height: 16),
                    if (_currentPosition != null) ...[
                      _buildInfoRow('Vĩ độ',
                          _currentPosition!.latitude.toStringAsFixed(6)),
                      _buildInfoRow('Kinh độ',
                          _currentPosition!.longitude.toStringAsFixed(6)),
                      _buildInfoRow('Độ cao',
                          '${_currentPosition!.altitude.toStringAsFixed(1)} m'),
                      _buildInfoRow('Độ chính xác',
                          '${_currentPosition!.accuracy.toStringAsFixed(1)} m'),
                      _buildInfoRow('Tốc độ',
                          '${_currentPosition!.speed.toStringAsFixed(1)} m/s'),
                      if (_currentAddress != null) ...[
                        const Divider(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.place,
                                size: 16, color: Colors.grey),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_currentAddress!,
                                  style: const TextStyle(
                                      fontSize: 14, color: Colors.black87)),
                            ),
                          ],
                        ),
                      ],
                    ] else
                      const Text('Nhấn "Lấy vị trí" để bắt đầu',
                          style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),

            // Position history
            if (_positionHistory.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Lịch sử vị trí (${_positionHistory.length} điểm)',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...(_positionHistory.reversed.take(10).toList())
                  .asMap()
                  .entries
                  .map((entry) {
                final pos = entry.value;
                return Card(
                  child: ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.teal,
                      child: Text('${entry.key + 1}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12)),
                    ),
                    title: Text(
                        '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}'),
                    subtitle: Text(
                        'Độ cao: ${pos.altitude.toStringAsFixed(1)}m | Tốc độ: ${pos.speed.toStringAsFixed(1)}m/s'),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
