import 'dart:async';
import 'package:flutter/material.dart';
import '../../services/sensor_service.dart';

/// Sensor screen showing live accelerometer/gyroscope data (requirement 07).
/// Demonstrates Stream subscription for real-time data (requirement 01).
class SensorScreen extends StatefulWidget {
  const SensorScreen({super.key});

  @override
  State<SensorScreen> createState() => _SensorScreenState();
}

class _SensorScreenState extends State<SensorScreen> {
  final SensorService _sensorService = SensorService();

  SensorData? _accelerometerData;
  SensorData? _gyroscopeData;
  SensorData? _magnetometerData;

  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;
  StreamSubscription? _magnetSub;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() {
    try {
      _accelSub = _sensorService.accelerometerStream.listen(
        (data) => setState(() => _accelerometerData = data),
        onError: (e) =>
            setState(() => _errorMessage = 'Accelerometer không khả dụng'),
      );

      _gyroSub = _sensorService.gyroscopeStream.listen(
        (data) => setState(() => _gyroscopeData = data),
        onError: (e) =>
            setState(() => _errorMessage = 'Gyroscope không khả dụng'),
      );

      _magnetSub = _sensorService.magnetometerStream.listen(
        (data) => setState(() => _magnetometerData = data),
        onError: (e) =>
            setState(() => _errorMessage = 'Magnetometer không khả dụng'),
      );
    } catch (e) {
      setState(() => _errorMessage = 'Cảm biến không khả dụng trên thiết bị này');
    }
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _magnetSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cảm biến thiết bị'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_errorMessage!,
                    style: const TextStyle(color: Colors.orange)),
              ),

            _buildSensorCard(
              title: 'Accelerometer',
              subtitle: 'Đo gia tốc thiết bị (bao gồm trọng lực)',
              icon: Icons.speed,
              data: _accelerometerData,
              color: Colors.blue,
            ),
            const SizedBox(height: 12),

            _buildSensorCard(
              title: 'Gyroscope',
              subtitle: 'Đo tốc độ xoay của thiết bị',
              icon: Icons.rotate_right,
              data: _gyroscopeData,
              color: Colors.green,
            ),
            const SizedBox(height: 12),

            _buildSensorCard(
              title: 'Magnetometer',
              subtitle: 'Đo từ trường xung quanh thiết bị',
              icon: Icons.explore,
              data: _magnetometerData,
              color: Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required SensorData? data,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(width: 8),
                Text(title,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            const Divider(height: 16),
            if (data != null) ...[
              _buildAxisRow('X', data.x, color),
              _buildAxisRow('Y', data.y, color),
              _buildAxisRow('Z', data.z, color),
            ] else
              const Text('Đang chờ dữ liệu...',
                  style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildAxisRow(String axis, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(axis,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          Expanded(
            child: LinearProgressIndicator(
              value: (value.abs() / 20).clamp(0.0, 1.0),
              backgroundColor: color.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: Text(value.toStringAsFixed(3),
                textAlign: TextAlign.right,
                style: const TextStyle(fontFamily: 'monospace')),
          ),
        ],
      ),
    );
  }
}
