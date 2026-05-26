import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

/// Local storage for [UserModel] when Firestore is disabled/unavailable.
class LocalUserProfileStorage {
  static const String _prefix = 'user_profile_';

  Future<void> saveUserProfile(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_prefix${user.uid}',
      jsonEncode(user.toJson()),
    );
  }

  Future<UserModel?> loadUserProfile(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefix$uid');
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return null;
    return UserModel.fromJson(decoded);
  }

  Future<void> clearUserProfile(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$uid');
  }
}

