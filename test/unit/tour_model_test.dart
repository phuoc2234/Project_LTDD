import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1_fellow4u_1/models/tour_model.dart';

/// Unit tests for TourModel (requirement 06 - Unit Test).
void main() {
  group('TourModel', () {
    final testJson = {
      'imageUrl': 'https://example.com/tour.jpg',
      'title': 'Da Nang - Ba Na - Hoi An',
      'date': 'Jan 30, 2024',
      'price': '\$400.00',
      'days': '3 days',
    };

    test('fromJson tạo đúng đối tượng TourModel', () {
      final tour = TourModel.fromJson(testJson);

      expect(tour.imageUrl, 'https://example.com/tour.jpg');
      expect(tour.title, 'Da Nang - Ba Na - Hoi An');
      expect(tour.date, 'Jan 30, 2024');
      expect(tour.price, '\$400.00');
      expect(tour.days, '3 days');
    });

    test('toJson trả về Map đúng format', () {
      final tour = TourModel.fromJson(testJson);
      final json = tour.toJson();

      expect(json['imageUrl'], testJson['imageUrl']);
      expect(json['title'], testJson['title']);
      expect(json['date'], testJson['date']);
      expect(json['price'], testJson['price']);
      expect(json['days'], testJson['days']);
    });

    test('fromJson xử lý dữ liệu null với giá trị mặc định', () {
      final tour = TourModel.fromJson({});

      expect(tour.imageUrl, '');
      expect(tour.title, '');
      expect(tour.date, '');
      expect(tour.price, '');
      expect(tour.days, '');
    });

    test('fromJson parse danh sách JSON', () {
      final jsonList = [testJson, testJson, testJson];
      final tours = jsonList.map((e) => TourModel.fromJson(e)).toList();

      expect(tours.length, 3);
      expect(tours.every((t) => t.title == 'Da Nang - Ba Na - Hoi An'), true);
    });
  });
}
