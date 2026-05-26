import 'dart:async';
import 'package:flutter/material.dart';
import '../models/travel_news_model.dart';
import '../services/api_service.dart';

/// Travel news state management using Provider (requirement 02).
class TravelNewsProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<TravelNewsModel> _newsList = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _streamSub;

  TravelNewsProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  List<TravelNewsModel> get newsList => _newsList;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load travel news using Future/async-await.
  Future<void> loadNews() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _newsList = await _apiService.fetchTravelNews();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Subscribe to auto-refreshing news stream.
  void startNewsStream() {
    _streamSub?.cancel();
    _streamSub = _apiService.travelNewsStream().listen(
      (data) {
        _newsList = data;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  void stopNewsStream() {
    _streamSub?.cancel();
    _streamSub = null;
  }

  @override
  void dispose() {
    stopNewsStream();
    super.dispose();
  }
}
