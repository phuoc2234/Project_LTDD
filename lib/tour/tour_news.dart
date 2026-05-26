// lib/tour.dart

class Tour {
  final String id;
  final String imageUrl; // URL for the tour image
  final String title;    // Title of the tour
  final String date;     // Date of the tour
  final String price;    // Price of the tour
  final String days;     // Duration of the tour in days

  // Constructor for the Tour class
  Tour({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.date,
    required this.price,
    required this.days,
  });

  // Factory constructor to create a Tour object from JSON
  factory Tour.fromJson(Map<String, dynamic> json) {
    return Tour(
      id: json['_id']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      price: json['price']?.toString() ?? '',
      days: json['days']?.toString() ?? '',
    );
  }
}
