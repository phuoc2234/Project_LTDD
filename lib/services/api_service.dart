import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/guide_model.dart';
import '../models/tour_model.dart';
import '../models/travel_news_model.dart';

class ApiService {
  final String _baseUrl;
  final http.Client _client;

  ApiService({
    String baseUrl = 'http://localhost:4000/api',
    http.Client? client,
  })  : _baseUrl = baseUrl,
        _client = client ?? http.Client();

  Future<Map<String, dynamic>> createUser({
    required String fullName,
    required String email,
    required String password,
    required String role,
  }) async {
    final uri = Uri.parse('$_baseUrl/users');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': role,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(_extractError(response, 'Tao user that bai.'));
    }

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  Future<List<TourModel>> fetchTours() async {
    final maps = await _getList('/tours');
    return maps.map((e) => TourModel.fromJson(e)).toList();
  }

  Future<List<GuideModel>> fetchGuides() async {
    final maps = await _getList('/guides');
    return maps.map((e) => GuideModel.fromJson(e)).toList();
  }

  Future<GuideModel> createGuide({
    required String name,
    required String location,
    required int reviews,
    required String cardImage,
    required String avatarAsset,
    required String headerAsset,
  }) async {
    final uri = Uri.parse('$_baseUrl/guides');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'location': location,
        'reviews': reviews,
        'cardImage': cardImage,
        'avatarAsset': avatarAsset,
        'headerAsset': headerAsset,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception(_extractError(response, 'Tao guide that bai.'));
    }
    return GuideModel.fromJson(
        Map<String, dynamic>.from(jsonDecode(response.body)));
  }

  Future<GuideModel> updateGuide(
    String id, {
    String? name,
    String? location,
    int? reviews,
    String? cardImage,
    String? avatarAsset,
    String? headerAsset,
  }) async {
    final uri = Uri.parse('$_baseUrl/guides/$id');
    final payload = <String, dynamic>{};
    if (name != null) payload['name'] = name;
    if (location != null) payload['location'] = location;
    if (reviews != null) payload['reviews'] = reviews;
    if (cardImage != null) payload['cardImage'] = cardImage;
    if (avatarAsset != null) payload['avatarAsset'] = avatarAsset;
    if (headerAsset != null) payload['headerAsset'] = headerAsset;

    final response = await _client.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Cap nhat guide that bai.'));
    }
    return GuideModel.fromJson(
        Map<String, dynamic>.from(jsonDecode(response.body)));
  }

  Future<void> deleteGuide(String id) async {
    final uri = Uri.parse('$_baseUrl/guides/$id');
    final response = await _client.delete(uri);
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Xoa guide that bai.'));
    }
  }

  Future<TourModel> createTour({
    required String imageUrl,
    required String title,
    required String date,
    required String price,
    required String days,
  }) async {
    final uri = Uri.parse('$_baseUrl/tours');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'imageUrl': imageUrl,
        'title': title,
        'date': date,
        'price': price,
        'days': days,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception(_extractError(response, 'Tao tour that bai.'));
    }
    return TourModel.fromJson(
        Map<String, dynamic>.from(jsonDecode(response.body)));
  }

  Future<TourModel> fetchTourById(String id) async {
    final uri = Uri.parse('$_baseUrl/tours/$id');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Lay chi tiet tour that bai.'));
    }
    return TourModel.fromJson(
        Map<String, dynamic>.from(jsonDecode(response.body)));
  }

  Future<TourModel> updateTour(
    String id, {
    String? imageUrl,
    String? title,
    String? date,
    String? price,
    String? days,
  }) async {
    final uri = Uri.parse('$_baseUrl/tours/$id');
    final payload = <String, dynamic>{};
    if (imageUrl != null) payload['imageUrl'] = imageUrl;
    if (title != null) payload['title'] = title;
    if (date != null) payload['date'] = date;
    if (price != null) payload['price'] = price;
    if (days != null) payload['days'] = days;

    final response = await _client.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Cap nhat tour that bai.'));
    }
    return TourModel.fromJson(
        Map<String, dynamic>.from(jsonDecode(response.body)));
  }

  Future<void> deleteTour(String id) async {
    final uri = Uri.parse('$_baseUrl/tours/$id');
    final response = await _client.delete(uri);
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Xoa tour that bai.'));
    }
  }

  Future<List<TravelNewsModel>> fetchTravelNews() async {
    return fetchNews(category: 'travel-news');
  }

  Future<List<TravelNewsModel>> fetchNews({String? category}) async {
    final path = category == null ? '/news' : '/news?category=$category';
    final maps = await _getList(path);
    return maps.map((e) => TravelNewsModel.fromJson(e)).toList();
  }

  Future<List<TravelNewsModel>> fetchFavouriteNews() async {
    return fetchNews(category: 'favourite-news');
  }

  Future<TravelNewsModel> createNews({
    required String imageUrl,
    required String title,
    required String date,
    required String category,
  }) async {
    final uri = Uri.parse('$_baseUrl/news');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'imageUrl': imageUrl,
        'title': title,
        'date': date,
        'category': category,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception(_extractError(response, 'Tao news that bai.'));
    }
    return TravelNewsModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<TravelNewsModel> fetchNewsById(String id) async {
    final uri = Uri.parse('$_baseUrl/news/$id');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Lay chi tiet news that bai.'));
    }
    return TravelNewsModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<TravelNewsModel> updateNews(
    String id, {
    String? imageUrl,
    String? title,
    String? date,
    String? category,
  }) async {
    final uri = Uri.parse('$_baseUrl/news/$id');
    final payload = <String, dynamic>{};
    if (imageUrl != null) payload['imageUrl'] = imageUrl;
    if (title != null) payload['title'] = title;
    if (date != null) payload['date'] = date;
    if (category != null) payload['category'] = category;

    final response = await _client.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Cap nhat news that bai.'));
    }
    return TravelNewsModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<void> deleteNews(String id) async {
    final uri = Uri.parse('$_baseUrl/news/$id');
    final response = await _client.delete(uri);
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Xoa news that bai.'));
    }
  }

  Stream<List<TourModel>> tourStream({
    Duration interval = const Duration(seconds: 30),
  }) async* {
    while (true) {
      try {
        yield await fetchTours();
      } catch (_) {
        yield [];
      }
      await Future.delayed(interval);
    }
  }

  Stream<List<TravelNewsModel>> travelNewsStream({
    Duration interval = const Duration(seconds: 30),
  }) async* {
    while (true) {
      try {
        yield await fetchTravelNews();
      } catch (_) {
        yield [];
      }
      await Future.delayed(interval);
    }
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    try {
      final uri = Uri.parse('$_baseUrl$path');
      final response = await _client.get(uri);

      if (response.statusCode != 200) {
        return _fallbackData(path);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        return _fallbackData(path);
      }

      final list = decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      if (list.isEmpty) {
        return _fallbackData(path);
      }

      return list;
    } catch (_) {
      return _fallbackData(path);
    }
  }

  List<Map<String, dynamic>> _fallbackData(String path) {
    if (path == '/tours') {
      return const [
        {
          '_id': 'fallback_1',
          'imageUrl': 'assets/images/Mask Group 4.png',
          'title': 'Da Nang - Ba Na - Hoi An',
          'date': '30/01/2024',
          'price': '400 USD',
          'days': '3 ngay',
        },
        {
          '_id': 'fallback_2',
          'imageUrl': 'assets/images/Mask Group 5.png',
          'title': 'Melbourne - Sydney',
          'date': '15/06/2024',
          'price': '600 USD',
          'days': '5 ngay',
        },
        {
          '_id': 'fallback_3',
          'imageUrl': 'assets/images/Mask Group 6.png',
          'title': 'Ha Noi - Vinh Ha Long',
          'date': '28/01/2024',
          'price': '300 USD',
          'days': '3 ngay',
        },
      ];
    }

    if (path == '/guides') {
      return const [
        {
          '_id': 'fallback_guide_1',
          'name': 'Tuan Tran',
          'location': 'Danang, Vietnam',
          'reviews': 127,
          'cardImage': 'assets/images/Tuan.png',
          'avatarAsset': 'assets/images/Tuan Tran 2.png',
          'headerAsset': 'assets/images/dragon-bridge-03 2.png',
        },
        {
          '_id': 'fallback_guide_2',
          'name': 'Emmy',
          'location': 'Hanoi, Vietnam',
          'reviews': 127,
          'cardImage': 'assets/images/Emmy.png',
          'avatarAsset': 'assets/images/Emmy.png',
          'headerAsset': 'assets/images/hoguom.png',
        },
      ];
    }

    if (path == '/news/travel') {
      return const [
        {
          '_id': 'fallback_news_1',
          'imageUrl': 'assets/images/vanmieu.png',
          'title': 'Kham pha Van Mieu - Quoc Tu Giam',
          'date': '12/03/2024',
          'category': 'travel-news',
        },
        {
          '_id': 'fallback_news_2',
          'imageUrl': 'assets/images/mausoleum.png',
          'title': 'Lang Chu tich Ho Chi Minh mo cua tro lai',
          'date': '08/03/2024',
          'category': 'travel-news',
        },
      ];
    }

    if (path == '/news/favourite' || path == '/news?category=favourite-news') {
      return const [
        {
          '_id': 'fallback_news_f1',
          'imageUrl': 'assets/images/Mask Group 1.png',
          'title': 'Thong bao: Tour Da Nang con 3 suat cuoi tuan',
          'date': '24/03/2024',
          'category': 'favourite-news',
        },
        {
          '_id': 'fallback_news_f2',
          'imageUrl': 'assets/images/Mask Group 2.png',
          'title': 'Uu dai Guide: tang 10% hoa hong thang 4',
          'date': '22/03/2024',
          'category': 'favourite-news',
        },
      ];
    }

    if (path == '/news' || path == '/news?category=travel-news') {
      return const [
        {
          '_id': 'fallback_news_1',
          'imageUrl': 'assets/images/vanmieu.png',
          'title': 'Kham pha Van Mieu - Quoc Tu Giam',
          'date': '12/03/2024',
          'category': 'travel-news',
        },
      ];
    }

    return const [];
  }

  String _extractError(http.Response response, String fallbackMessage) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString();
        if (message != null && message.isNotEmpty) {
          return '$message (HTTP ${response.statusCode})';
        }
      }
    } catch (_) {
      // Ignore parsing error.
    }
    return '$fallbackMessage (HTTP ${response.statusCode})';
  }
}
