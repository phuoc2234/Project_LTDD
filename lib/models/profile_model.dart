class ProfileModel {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final String avatarUrl;
  final String coverUrl;
  final bool notificationsEnabled;
  final List<String> languages;
  final List<ProfilePhotoModel> photos;
  final List<ProfileJourneyModel> journeys;

  const ProfileModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.avatarUrl,
    required this.coverUrl,
    required this.notificationsEnabled,
    required this.languages,
    required this.photos,
    required this.journeys,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json["_id"]?.toString() ?? "",
      fullName: json["fullName"]?.toString() ?? "",
      email: json["email"]?.toString() ?? "",
      role: json["role"]?.toString() ?? "Traveler",
      avatarUrl: json["avatarUrl"]?.toString() ?? "",
      coverUrl: json["coverUrl"]?.toString() ?? "",
      notificationsEnabled: json["notificationsEnabled"] == true,
      languages: (json["languages"] as List?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
      photos: (json["photos"] as List?)
              ?.whereType<Map>()
              .map((item) => ProfilePhotoModel.fromJson(Map<String, dynamic>.from(item)))
              .toList() ??
          const [],
      journeys: (json["journeys"] as List?)
              ?.whereType<Map>()
              .map((item) => ProfileJourneyModel.fromJson(Map<String, dynamic>.from(item)))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "fullName": fullName,
      "email": email,
      "role": role,
      "avatarUrl": avatarUrl,
      "coverUrl": coverUrl,
      "notificationsEnabled": notificationsEnabled,
      "languages": languages,
      "photos": photos.map((item) => item.toJson()).toList(),
      "journeys": journeys.map((item) => item.toJson()).toList(),
    };
  }
}

class ProfilePhotoModel {
  final String id;
  final String imageUrl;

  const ProfilePhotoModel({
    required this.id,
    required this.imageUrl,
  });

  factory ProfilePhotoModel.fromJson(Map<String, dynamic> json) {
    return ProfilePhotoModel(
      id: json["_id"]?.toString() ?? "",
      imageUrl: json["imageUrl"]?.toString() ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "imageUrl": imageUrl,
    };
  }
}

class ProfileJourneyModel {
  final String id;
  final String title;
  final String location;
  final String date;
  final String imageUrl;
  final int likes;

  const ProfileJourneyModel({
    required this.id,
    required this.title,
    required this.location,
    required this.date,
    required this.imageUrl,
    required this.likes,
  });

  factory ProfileJourneyModel.fromJson(Map<String, dynamic> json) {
    return ProfileJourneyModel(
      id: json["_id"]?.toString() ?? "",
      title: json["title"]?.toString() ?? "",
      location: json["location"]?.toString() ?? "",
      date: json["date"]?.toString() ?? "",
      imageUrl: json["imageUrl"]?.toString() ?? "",
      likes: int.tryParse(json["likes"]?.toString() ?? "0") ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "title": title,
      "location": location,
      "date": date,
      "imageUrl": imageUrl,
      "likes": likes,
    };
  }
}
