import 'package:flutter_application_1_fellow4u_1/services/api_service.dart';
import 'favourite_news.dart';

class TravelNewsService {
  final ApiService _apiService;

  TravelNewsService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<TravelNews1>> fetchTravelNews() async {
    final favourites = await _apiService.fetchFavouriteNews();
    return favourites.map((m) => TravelNews1.fromJson(m.toJson())).toList();
  }
}
