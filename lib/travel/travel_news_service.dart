import 'package:flutter_application_1_fellow4u_1/services/api_service.dart';
import 'travel_news.dart';

class TravelNewsService {
  final ApiService _apiService;

  TravelNewsService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<TravelNews>> fetchTravelNews() async {
    final news = await _apiService.fetchTravelNews();
    return news.map((m) => TravelNews.fromJson(m.toJson())).toList();
  }
}
