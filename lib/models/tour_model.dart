/// Tour data model parsed from REST API JSON.
class TourModel {
  final String id;
  final String imageUrl;
  final String title;
  final String date;
  final String price;
  final String days;

  TourModel({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.date,
    required this.price,
    required this.days,
  });

  factory TourModel.fromJson(Map<String, dynamic> json) {
    return TourModel(
      id: json['_id']?.toString() ?? '',
      imageUrl: json['imageUrl'] ?? '',
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      price: json['price'] ?? '',
      days: json['days'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'imageUrl': imageUrl,
      'title': title,
      'date': date,
      'price': price,
      'days': days,
    };
  }
}
