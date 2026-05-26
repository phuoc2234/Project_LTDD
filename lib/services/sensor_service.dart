import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';

/// Device sensor data model.
class SensorData {
  final double x;
  final double y;
  final double z;
  final String type;

  SensorData({
    required this.x,
    required this.y,
    required this.z,
    required this.type,
  });

  @override
  String toString() => '$type(x: ${x.toStringAsFixed(2)}, '
      'y: ${y.toStringAsFixed(2)}, z: ${z.toStringAsFixed(2)})';
}

/// Sensor service for accessing device accelerometer & gyroscope (requirement 07).
class SensorService {
  /// Accelerometer data stream (measures device acceleration including gravity).
  Stream<SensorData> get accelerometerStream {
    return accelerometerEventStream().map((event) => SensorData(
          x: event.x,
          y: event.y,
          z: event.z,
          type: 'Accelerometer',
        ));
  }

  /// User accelerometer data stream (excludes gravity).
  Stream<SensorData> get userAccelerometerStream {
    return userAccelerometerEventStream().map((event) => SensorData(
          x: event.x,
          y: event.y,
          z: event.z,
          type: 'UserAccelerometer',
        ));
  }

  /// Gyroscope data stream (measures device rotation).
  Stream<SensorData> get gyroscopeStream {
    return gyroscopeEventStream().map((event) => SensorData(
          x: event.x,
          y: event.y,
          z: event.z,
          type: 'Gyroscope',
        ));
  }

  /// Magnetometer data stream (measures magnetic field).
  Stream<SensorData> get magnetometerStream {
    return magnetometerEventStream().map((event) => SensorData(
          x: event.x,
          y: event.y,
          z: event.z,
          type: 'Magnetometer',
        ));
  }
}
