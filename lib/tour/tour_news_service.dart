import 'package:flutter_application_1_fellow4u_1/services/api_service.dart';
import 'tour_news.dart';

class TourService {
  final ApiService _apiService;

  TourService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<Tour>> fetchTours() async {
    final tours = await _apiService.fetchTours();
    return tours.map((m) => Tour.fromJson(m.toJson())).toList();
  }

  /// Dữ liệu mẫu khi file JSON lỗi / thiếu.
  static List<Tour> demoTours() {
    return [
      Tour(
        id: '',
        imageUrl: 'assets/images/Mask Group 4.png',
        title: 'Da Nang - Ba Na - Hoi An',
        date: '30/01/2024',
        price: '400 USD',
        days: '3 ngay',
      ),
      Tour(
        id: '',
        imageUrl: 'assets/images/Mask Group 5.png',
        title: 'Melbourne - Sydney',
        date: '15/06/2024',
        price: '600 USD',
        days: '5 ngay',
      ),
      Tour(
        id: '',
        imageUrl: 'assets/images/Mask Group 6.png',
        title: 'Hanoi - Ha Long Bay',
        date: '28/01/2024',
        price: '300 USD',
        days: '3 ngay',
      ),
    ];
  }
}
