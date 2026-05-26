import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/profile_model.dart';

class ProfileApiService {
  final String _baseUrl;
  final http.Client _client;

  ProfileApiService({
    String baseUrl = 'http://localhost:4000/api',
    http.Client? client,
  })  : _baseUrl = baseUrl,
        _client = client ?? http.Client();

  Uri _profileUri(String email, [String suffix = ""]) {
    return Uri.parse('$_baseUrl/profile$suffix').replace(
      queryParameters: {
        'email': email.trim().toLowerCase(),
      },
    );
  }

  Exception _apiException(http.Response response, String fallbackMessage) {
    final statusCode = response.statusCode;
    final raw = response.body.trim();
    if (raw.isEmpty) {
      return Exception('$fallbackMessage (HTTP $statusCode)');
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message']?.toString();
        final error = decoded['error']?.toString();
        final detail = [message, error].where((item) => item != null && item.isNotEmpty).join(' - ');
        if (detail.isNotEmpty) {
          return Exception('$detail (HTTP $statusCode)');
        }
      }
    } catch (_) {
      // Ignore JSON parse errors and fallback to raw text.
    }
    return Exception('$fallbackMessage (HTTP $statusCode): $raw');
  }

  Future<ProfileModel> fetchProfile(String email) async {
    final uri = _profileUri(email);
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw _apiException(response, 'Khong tai duoc profile.');
    }
    return ProfileModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<ProfileModel> updateProfile({
    required String email,
    String? fullName,
    String? nextEmail,
    String? role,
    String? avatarUrl,
    String? coverUrl,
    bool? notificationsEnabled,
    List<String>? languages,
  }) async {
    final uri = _profileUri(email);
    final payload = <String, dynamic>{};
    if (fullName != null) payload['fullName'] = fullName;
    if (nextEmail != null) payload['email'] = nextEmail;
    if (role != null) payload['role'] = role;
    if (avatarUrl != null) payload['avatarUrl'] = avatarUrl;
    if (coverUrl != null) payload['coverUrl'] = coverUrl;
    if (notificationsEnabled != null) {
      payload['notificationsEnabled'] = notificationsEnabled;
    }
    if (languages != null) payload['languages'] = languages;

    final response = await _client.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode != 200) {
      throw _apiException(response, 'Cap nhat profile that bai.');
    }
    return ProfileModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<ProfileModel> likeJourney(
    String email,
    String journeyId, {
    int delta = 1,
  }) async {
    final uri = _profileUri(email, '/journeys/$journeyId/like');
    final response = await _client.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'delta': delta}),
    );
    if (response.statusCode != 200) {
      throw _apiException(response, 'Khong cap nhat duoc luot thich.');
    }
    return ProfileModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<ProfileModel> addPhoto(String email, String imageUrl) async {
    final uri = _profileUri(email, '/photos');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'imageUrl': imageUrl}),
    );
    if (response.statusCode != 201) {
      throw _apiException(response, 'Khong them duoc photo.');
    }
    return ProfileModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<ProfileModel> deletePhoto(String email, String photoId) async {
    final uri = _profileUri(email, '/photos/$photoId');
    final response = await _client.delete(uri);
    if (response.statusCode != 200) {
      throw _apiException(response, 'Khong xoa duoc photo.');
    }
    return ProfileModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<ProfileModel> addJourney({
    required String email,
    required String title,
    required String location,
    required String date,
    required String imageUrl,
    int likes = 0,
  }) async {
    final uri = _profileUri(email, '/journeys');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'title': title,
        'location': location,
        'date': date,
        'imageUrl': imageUrl,
        'likes': likes,
      }),
    );
    if (response.statusCode != 201) {
      throw _apiException(response, 'Khong them duoc journey.');
    }
    return ProfileModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }

  Future<ProfileModel> deleteJourney(String email, String journeyId) async {
    final uri = _profileUri(email, '/journeys/$journeyId');
    final response = await _client.delete(uri);
    if (response.statusCode != 200) {
      throw _apiException(response, 'Khong xoa duoc journey.');
    }
    return ProfileModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(response.body)),
    );
  }
}
