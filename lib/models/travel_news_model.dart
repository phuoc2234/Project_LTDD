/// Travel news data model parsed from REST API JSON.
class TravelNewsModel {
  final String id;
  final String imageUrl;
  final String title;
  final String date;
  final String category;

  TravelNewsModel({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.date,
    required this.category,
  });

  factory TravelNewsModel.fromJson(Map<String, dynamic> json) {
    return TravelNewsModel(
      id: json['_id']?.toString() ?? '',
      imageUrl: json['imageUrl'] ?? '',
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      category: json['category']?.toString() ?? 'travel-news',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'imageUrl': imageUrl,
      'title': title,
      'date': date,
      'category': category,
    };
  }
}
