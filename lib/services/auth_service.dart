import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Authentication service wrapper.
/// Handles sign-in, sign-up, password reset, sign-out (requirement 05).
class AuthService {
  final FirebaseAuth _auth;

  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  /// Current logged-in user (null if not authenticated).
  User? get currentUser => _auth.currentUser;

  /// Auth state changes stream for reactive UI updates.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email & password.
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  /// Create new account with email & password.
  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  /// Send password reset email.
  Future<void> resetPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  /// Sign out current user.
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Map Firebase error codes to Vietnamese user-friendly messages.
  Exception _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return Exception('Không tìm thấy tài khoản với email này');
      case 'wrong-password':
        return Exception('Mật khẩu không đúng');
      case 'email-already-in-use':
        return Exception('Email đã được sử dụng');
      case 'weak-password':
        return Exception('Mật khẩu quá yếu (tối thiểu 6 ký tự)');
      case 'invalid-email':
        return Exception('Email không hợp lệ');
      case 'too-many-requests':
        return Exception('Quá nhiều lần thử, vui lòng thử lại sau');
      default:
        return Exception('Lỗi xác thực: $code');
    }
  }
}
