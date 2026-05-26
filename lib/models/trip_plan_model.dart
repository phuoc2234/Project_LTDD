class TripPlanModel {
  final String? id;
  final String tripName;
  final String location;
  final String date;
  final String timeFrom;
  final String timeTo;
  final int travelers;
  final String fee;
  final String language;
  final String guideName;
  final String avatar;
  final String imageUrl;
  final List<String> attractions;
  final String category;
  final String status;
  final int paidPercent;
  final List<TripOfferModel> offers;

  const TripPlanModel({
    this.id,
    required this.tripName,
    required this.location,
    required this.date,
    required this.timeFrom,
    required this.timeTo,
    required this.travelers,
    required this.fee,
    required this.language,
    required this.guideName,
    required this.avatar,
    required this.imageUrl,
    required this.attractions,
    required this.category,
    this.status = "waiting",
    this.paidPercent = 0,
    this.offers = const [],
  });

  factory TripPlanModel.fromJson(Map<String, dynamic> json) {
    return TripPlanModel(
      id: json["_id"]?.toString(),
      tripName: json["tripName"]?.toString() ?? "",
      location: json["location"]?.toString() ?? "",
      date: json["date"]?.toString() ?? "",
      timeFrom: json["timeFrom"]?.toString() ?? "",
      timeTo: json["timeTo"]?.toString() ?? "",
      travelers: int.tryParse(json["travelers"]?.toString() ?? "1") ?? 1,
      fee: json["fee"]?.toString() ?? "",
      language: json["language"]?.toString() ?? "",
      guideName: json["guideName"]?.toString() ?? "",
      avatar: json["avatar"]?.toString() ?? "",
      imageUrl: json["imageUrl"]?.toString() ?? "",
      attractions: (json["attractions"] as List?)
              ?.map((item) => item.toString())
              .toList() ??
          const [],
      category: json["category"]?.toString() ?? "current",
      status: json["status"]?.toString() ?? "waiting",
      paidPercent: int.tryParse(json["paidPercent"]?.toString() ?? "0") ?? 0,
      offers: (json["offers"] as List?)
              ?.whereType<Map>()
              .map((item) =>
                  TripOfferModel.fromJson(Map<String, dynamic>.from(item)))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) "_id": id,
      "tripName": tripName,
      "location": location,
      "date": date,
      "timeFrom": timeFrom,
      "timeTo": timeTo,
      "travelers": travelers,
      "fee": fee,
      "language": language,
      "guideName": guideName,
      "avatar": avatar,
      "imageUrl": imageUrl,
      "attractions": attractions,
      "category": category,
      "status": status,
      "paidPercent": paidPercent,
      "offers": offers.map((item) => item.toJson()).toList(),
    };
  }
}

class TripOfferModel {
  final String guideName;
  final String avatar;
  final double rating;
  final int reviews;
  final String feePerHour;
  final String note;
  final bool selected;

  const TripOfferModel({
    required this.guideName,
    required this.avatar,
    required this.rating,
    required this.reviews,
    required this.feePerHour,
    required this.note,
    this.selected = false,
  });

  factory TripOfferModel.fromJson(Map<String, dynamic> json) {
    return TripOfferModel(
      guideName: json["guideName"]?.toString() ?? "",
      avatar: json["avatar"]?.toString() ?? "",
      rating: double.tryParse(json["rating"]?.toString() ?? "0") ?? 0,
      reviews: int.tryParse(json["reviews"]?.toString() ?? "0") ?? 0,
      feePerHour: json["feePerHour"]?.toString() ?? "",
      note: json["note"]?.toString() ?? "",
      selected: json["selected"] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "guideName": guideName,
      "avatar": avatar,
      "rating": rating,
      "reviews": reviews,
      "feePerHour": feePerHour,
      "note": note,
      "selected": selected,
    };
  }
}
