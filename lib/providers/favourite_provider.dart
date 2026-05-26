import 'dart:async';
import 'package:flutter/material.dart';
import '../models/travel_news_model.dart';
import '../services/api_service.dart';
import '../services/firestore_service.dart';

/// Favourite items state management using Provider (requirement 02).
/// Combines API data + Firestore user favourites (requirement 05).
class FavouriteProvider extends ChangeNotifier {
  final ApiService _apiService;
  final FirestoreService _firestoreService;

  List<TravelNewsModel> _apiNews = [];
  List<Map<String, dynamic>> _userFavourites = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _favouritesSub;

  FavouriteProvider({
    ApiService? apiService,
    FirestoreService? firestoreService,
  })  : _apiService = apiService ?? ApiService(),
        _firestoreService = firestoreService ?? FirestoreService();

  List<TravelNewsModel> get apiNews => _apiNews;
  List<Map<String, dynamic>> get userFavourites => _userFavourites;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load notification/favourite news from API.
  Future<void> loadFavouriteNews() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _apiNews = await _apiService.fetchFavouriteNews();
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Listen to user's Firestore favourites in real-time.
  void listenToUserFavourites(String uid) {
    _favouritesSub?.cancel();
    _favouritesSub = _firestoreService.favouritesStream(uid).listen(
      (data) {
        _userFavourites = data;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  /// Add item to Firestore favourites.
  Future<void> addToFavourites(String uid, Map<String, dynamic> item) async {
    try {
      await _firestoreService.addFavourite(uid, item);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Remove item from Firestore favourites.
  Future<void> removeFromFavourites(String uid, String docId) async {
    try {
      await _firestoreService.removeFavourite(uid, docId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void stopListening() {
    _favouritesSub?.cancel();
    _favouritesSub = null;
  }

  @override
  void dispose() {
    stopListening();
    super.dispose();
  }
}
