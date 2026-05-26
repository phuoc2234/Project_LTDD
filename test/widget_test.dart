import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1_fellow4u_1/models/user_model.dart';
import 'package:flutter_application_1_fellow4u_1/models/tour_model.dart';
import 'package:flutter_application_1_fellow4u_1/models/travel_news_model.dart';

/// Smoke test - verify core models work correctly.
void main() {
  test('UserModel smoke test', () {
    final user = UserModel(
      uid: '1',
      email: 'test@test.com',
      firstName: 'Test',
      lastName: 'User',
      role: 'Traveler',
      country: 'Vietnam',
      createdAt: DateTime.now(),
    );
    expect(user.fullName, 'Test User');
  });

  test('TourModel smoke test', () {
    final tour = TourModel.fromJson({
      'imageUrl': 'url',
      'title': 'Tour',
      'date': 'date',
      'price': '100',
      'days': '3',
    });
    expect(tour.title, 'Tour');
  });

  test('TravelNewsModel smoke test', () {
    final news = TravelNewsModel.fromJson({
      'imageUrl': 'url',
      'title': 'News',
      'date': 'date',
    });
    expect(news.title, 'News');
  });
}
