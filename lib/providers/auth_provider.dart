import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../config/app_config.dart';
import '../services/firestore_service.dart';
import '../services/local_user_profile_storage.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

/// Authentication state management using Provider + ChangeNotifier (requirement 02).
/// Manages login/signup/logout state and user profile data.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final FirestoreService _firestoreService;
  final LocalUserProfileStorage _localStorage;
  final ApiService _apiService;

  User? _firebaseUser;
  UserModel? _userProfile;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({
    AuthService? authService,
    FirestoreService? firestoreService,
    LocalUserProfileStorage? localStorage,
    ApiService? apiService,
  })  : _authService = authService ?? AuthService(),
        _firestoreService = firestoreService ?? FirestoreService(),
        _localStorage = localStorage ?? LocalUserProfileStorage(),
        _apiService = apiService ?? ApiService() {
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  // ── Getters ──

  User? get firebaseUser => _firebaseUser;
  UserModel? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _firebaseUser != null;
  String? get errorMessage => _errorMessage;

  // ── Auth state listener ──

  Future<void> _onAuthStateChanged(User? user) async {
    _firebaseUser = user;
    if (user != null) {
      if (kEnableFirestore) {
        try {
          _userProfile = await _firestoreService.getUser(user.uid);
        } catch (_) {
          // If Firestore fails, fallback to local storage.
          _userProfile = await _localStorage.loadUserProfile(user.uid);
        }
      }

      // If Firestore is disabled/unavailable, or document missing -> local.
      _userProfile ??= await _localStorage.loadUserProfile(user.uid);
      _userProfile ??= UserModel.fromMinimalAuth(
        uid: user.uid,
        email: user.email,
      );
    } else {
      _userProfile = null;
    }
    notifyListeners();
  }

  // ── Sign In ──

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.signIn(email: email, password: password);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // ── Sign Up ──

  Future<bool> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
    required String country,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final credential =
          await _authService.signUp(email: email, password: password);

      final normalizedRole = role.trim().toLowerCase();
      final fullName = '${firstName.trim()} ${lastName.trim()}'.trim();

      try {
        await _apiService.createUser(
          fullName: fullName,
          email: email.trim(),
          password: password,
          role: normalizedRole,
        );
      } catch (e) {
        await credential.user?.delete();
        rethrow;
      }

      final userModel = UserModel(
        uid: credential.user!.uid,
        email: email,
        firstName: firstName,
        lastName: lastName,
        role: role,
        country: country,
        createdAt: DateTime.now(),
      );
      if (kEnableFirestore) {
        await _firestoreService.createUser(userModel);
      }
      // Always persist role/profile locally so admin permissions still work
      // when Firestore is disabled or the client is offline.
      await _localStorage.saveUserProfile(userModel);

      _userProfile = userModel;

      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // ── Forgot Password ──

  Future<bool> resetPassword({required String email}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.resetPassword(email: email);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _setLoading(false);
      return false;
    }
  }

  // ── Sign Out ──

  Future<void> signOut() async {
    final uid = _userProfile?.uid;
    await _authService.signOut();
    _firebaseUser = null;
    _userProfile = null;
    if (uid != null) {
      await _localStorage.clearUserProfile(uid);
    }
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
