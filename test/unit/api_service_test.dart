import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1_fellow4u_1/services/api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ApiService', () {
    late ApiService apiService;

    setUp(() {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/tours')) {
          return http.Response(
            '[{"imageUrl":"img","title":"Tour A","date":"30/01/2024","price":"100 USD","days":"2 ngay"}]',
            200,
          );
        }
        if (request.url.path.endsWith('/news/travel')) {
          return http.Response(
            '[{"imageUrl":"img","title":"News A","date":"30/01/2024"}]',
            200,
          );
        }
        if (request.url.path.endsWith('/news/favourite')) {
          return http.Response(
            '[{"imageUrl":"img","title":"Fav A","date":"30/01/2024"}]',
            200,
          );
        }
        return http.Response('[]', 404);
      });

      apiService = ApiService(
        baseUrl: 'http://localhost:4000/api',
        client: mockClient,
      );
    });

    test('fetchTours tra ve danh sach tour', () async {
      final tours = await apiService.fetchTours();
      expect(tours, isNotEmpty);
      expect(tours.first.title, isNotEmpty);
    });

    test('fetchTravelNews tra ve danh sach travel news', () async {
      final news = await apiService.fetchTravelNews();
      expect(news, isNotEmpty);
    });

    test('fetchFavouriteNews tra ve danh sach favourite news', () async {
      final list = await apiService.fetchFavouriteNews();
      expect(list, isNotEmpty);
    });

    test('tourStream tao stream hop le', () {
      final stream = apiService.tourStream(
        interval: const Duration(seconds: 5),
      );
      expect(stream, isA<Stream>());
    });

    test('travelNewsStream tao stream hop le', () {
      final stream = apiService.travelNewsStream(
        interval: const Duration(seconds: 5),
      );
      expect(stream, isA<Stream>());
    });
  });

  group('ApiService Stream', () {
    test('tourStream phat it nhat mot lan', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/tours')) {
          return http.Response(
            '[{"imageUrl":"img","title":"Tour A","date":"30/01/2024","price":"100 USD","days":"2 ngay"}]',
            200,
          );
        }
        return http.Response('[]', 200);
      });

      final apiService = ApiService(
        baseUrl: 'http://localhost:4000/api',
        client: mockClient,
      );
      final stream = apiService.tourStream(
        interval: const Duration(milliseconds: 100),
      );
      final firstEmission = await stream.first;
      expect(firstEmission, isA<List>());
      expect(firstEmission, isNotEmpty);
    });
  });
}
