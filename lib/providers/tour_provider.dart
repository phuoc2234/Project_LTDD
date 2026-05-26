import 'dart:async';
import 'package:flutter/material.dart';
import '../models/tour_model.dart';
import '../services/api_service.dart';

/// Tour state management using Provider (requirement 02).
/// Demonstrates Future + Stream data loading (requirement 01).
class TourProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<TourModel> _tours = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _streamSub;

  TourProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  List<TourModel> get tours => _tours;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load tours once using Future/async-await.
  Future<void> loadTours() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tours = await _apiService.fetchTours();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Subscribe to auto-refreshing tour stream.
  void startTourStream() {
    _streamSub?.cancel();
    _streamSub = _apiService.tourStream().listen(
      (data) {
        _tours = data;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  void stopTourStream() {
    _streamSub?.cancel();
    _streamSub = null;
  }

  @override
  void dispose() {
    stopTourStream();
    super.dispose();
  }
}
