/// User data model stored in Firestore.
class UserModel {
  final String uid;
  final String email;
  final String firstName;
  final String lastName;
  final String role; // 'Traveler' | 'Guide' | 'Admin'
  final String country;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.country,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      role: json['role'] ?? 'Traveler',
      country: json['country'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  /// Local fallback profile when Firestore is not available.
  /// Uses email local-part as a hint for `firstName`.
  factory UserModel.fromMinimalAuth({
    required String uid,
    String? email,
    String role = 'Traveler',
  }) {
    final e = (email ?? '').trim();
    final local = e.contains('@') ? e.split('@').first : e;
    return UserModel(
      uid: uid,
      email: e,
      firstName: local.isNotEmpty ? local : 'User',
      lastName: '',
      role: role,
      country: '',
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'role': role,
      'country': country,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get fullName => '$firstName $lastName';
}
