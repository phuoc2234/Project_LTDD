import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1_fellow4u_1/models/travel_news_model.dart';

/// Unit tests for TravelNewsModel (requirement 06 - Unit Test).
void main() {
  group('TravelNewsModel', () {
    final testJson = {
      'imageUrl': 'https://example.com/news.jpg',
      'title': 'Khám phá Đà Nẵng mùa hè',
      'date': 'Feb 15, 2024',
    };

    test('fromJson tạo đúng đối tượng', () {
      final news = TravelNewsModel.fromJson(testJson);

      expect(news.imageUrl, 'https://example.com/news.jpg');
      expect(news.title, 'Khám phá Đà Nẵng mùa hè');
      expect(news.date, 'Feb 15, 2024');
    });

    test('toJson trả về Map đúng format', () {
      final news = TravelNewsModel.fromJson(testJson);
      final json = news.toJson();

      expect(json, testJson);
    });

    test('fromJson xử lý dữ liệu null', () {
      final news = TravelNewsModel.fromJson({});

      expect(news.imageUrl, '');
      expect(news.title, '');
      expect(news.date, '');
    });

    test('roundtrip serialization', () {
      final original = TravelNewsModel.fromJson(testJson);
      final restored = TravelNewsModel.fromJson(original.toJson());

      expect(restored.imageUrl, original.imageUrl);
      expect(restored.title, original.title);
      expect(restored.date, original.date);
    });
  });
}
