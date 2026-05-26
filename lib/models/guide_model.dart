class GuideModel {
  final String id;
  final String name;
  final String location;
  final int reviews;
  final String cardImage;
  final String avatarAsset;
  final String headerAsset;

  const GuideModel({
    required this.id,
    required this.name,
    required this.location,
    required this.reviews,
    required this.cardImage,
    required this.avatarAsset,
    required this.headerAsset,
  });

  factory GuideModel.fromJson(Map<String, dynamic> json) {
    return GuideModel(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      reviews: int.tryParse(json['reviews']?.toString() ?? '0') ?? 0,
      cardImage: json['cardImage']?.toString() ?? '',
      avatarAsset: json['avatarAsset']?.toString() ?? '',
      headerAsset: json['headerAsset']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'location': location,
      'reviews': reviews,
      'cardImage': cardImage,
      'avatarAsset': avatarAsset,
      'headerAsset': headerAsset,
    };
  }
}
