import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

/// Firestore database service for CRUD operations.
/// Stores user profiles and favourites (requirement 05).
class FirestoreService {
  final FirebaseFirestore _db;

  FirestoreService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _db.collection('users');

  CollectionReference<Map<String, dynamic>> _favouritesRef(String uid) =>
      _db.collection('users').doc(uid).collection('favourites');

  // ── User Profile CRUD ──

  /// Save user profile after registration.
  Future<void> createUser(UserModel user) async {
    await _usersRef.doc(user.uid).set(user.toJson());
  }

  /// Get user profile by UID.
  Future<UserModel?> getUser(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromJson(doc.data()!);
  }

  /// Update user profile fields.
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _usersRef.doc(uid).update(data);
  }

  /// Stream user profile for real-time updates.
  Stream<UserModel?> userStream(String uid) {
    return _usersRef.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromJson(doc.data()!);
    });
  }

  // ── Favourites CRUD ──

  /// Add a tour/news to user's favourites.
  Future<void> addFavourite(String uid, Map<String, dynamic> item) async {
    await _favouritesRef(uid).add({
      ...item,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Remove a favourite item.
  Future<void> removeFavourite(String uid, String docId) async {
    await _favouritesRef(uid).doc(docId).delete();
  }

  /// Stream all favourite items for a user.
  Stream<List<Map<String, dynamic>>> favouritesStream(String uid) {
    return _favouritesRef(uid)
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['docId'] = doc.id;
              return data;
            }).toList());
  }
}
