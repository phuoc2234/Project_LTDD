import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/trip_plan_model.dart';

class TripApiService {
  final String _baseUrl;
  final http.Client _client;

  TripApiService({
    String baseUrl = 'http://localhost:4000/api',
    http.Client? client,
  })  : _baseUrl = baseUrl,
        _client = client ?? http.Client();

  Future<List<TripPlanModel>> fetchTrips({String? category}) async {
    final query = category == null ? '' : '?category=$category';
    final uri = Uri.parse('$_baseUrl/trips$query');
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Khong tai duoc danh sach trip.');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Du lieu trip khong hop le.');
    }

    return decoded
        .whereType<Map>()
        .map((item) => TripPlanModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<TripPlanModel> fetchTripById(String tripId) async {
    final uri = Uri.parse('$_baseUrl/trips/$tripId');
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Khong tai duoc chi tiet trip.'));
    }
    return TripPlanModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<TripPlanModel> createTrip(TripPlanModel trip) async {
    final uri = Uri.parse('$_baseUrl/trips');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(trip.toJson()..remove('_id')),
    );

    if (response.statusCode != 201) {
      throw Exception('Tao trip that bai.');
    }

    return TripPlanModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<void> deleteTrip(String tripId) async {
    final uri = Uri.parse('$_baseUrl/trips/$tripId');
    final response = await _client.delete(uri);
    if (response.statusCode != 200) {
      throw Exception('Xoa trip that bai.');
    }
  }

  Future<TripPlanModel> updateTrip(
    String tripId, {
    String? tripName,
    String? location,
    String? date,
    String? timeFrom,
    String? timeTo,
    int? travelers,
    String? fee,
    String? language,
    String? guideName,
    String? avatar,
    String? imageUrl,
    List<String>? attractions,
    String? category,
    String? status,
    int? paidPercent,
    List<TripOfferModel>? offers,
  }) async {
    final uri = Uri.parse('$_baseUrl/trips/$tripId');
    final payload = <String, dynamic>{};

    if (tripName != null) payload['tripName'] = tripName;
    if (location != null) payload['location'] = location;
    if (date != null) payload['date'] = date;
    if (timeFrom != null) payload['timeFrom'] = timeFrom;
    if (timeTo != null) payload['timeTo'] = timeTo;
    if (travelers != null) payload['travelers'] = travelers;
    if (fee != null) payload['fee'] = fee;
    if (language != null) payload['language'] = language;
    if (guideName != null) payload['guideName'] = guideName;
    if (avatar != null) payload['avatar'] = avatar;
    if (imageUrl != null) payload['imageUrl'] = imageUrl;
    if (attractions != null) payload['attractions'] = attractions;
    if (category != null) payload['category'] = category;
    if (status != null) payload['status'] = status;
    if (paidPercent != null) payload['paidPercent'] = paidPercent;
    if (offers != null) {
      payload['offers'] = offers.map((item) => item.toJson()).toList();
    }

    final response = await _client.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Cap nhat trip that bai.'));
    }
    return TripPlanModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<TripPlanModel> payTrip(String tripId, {int percent = 50}) async {
    final uri = Uri.parse('$_baseUrl/trips/$tripId/pay');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'percent': percent}),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Thanh toan trip that bai.'));
    }
    return TripPlanModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<TripPlanModel> chooseOffer(String tripId, int offerIndex) async {
    final uri = Uri.parse('$_baseUrl/trips/$tripId/choose-offer');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'offerIndex': offerIndex}),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Chon offer that bai.'));
    }
    return TripPlanModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<TripPlanModel> markFinished(String tripId) async {
    final uri = Uri.parse('$_baseUrl/trips/$tripId/mark-finished');
    final response = await _client.post(uri);
    if (response.statusCode != 200) {
      throw Exception(_extractError(response, 'Cap nhat trip that bai.'));
    }
    return TripPlanModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  String _extractError(http.Response response, String fallbackMessage) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString();
        final error = decoded['error']?.toString();
        final detail = [message, error]
            .where((item) => item != null && item.isNotEmpty)
            .join(' - ');
        if (detail.isNotEmpty) {
          return '$detail (HTTP ${response.statusCode})';
        }
      }
    } catch (_) {
      // Ignore decode failures.
    }
    return '$fallbackMessage (HTTP ${response.statusCode})';
  }
}
