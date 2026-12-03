import 'package:firebase_auth/firebase_auth.dart';

abstract interface class AuthService {
  Stream<String?> authStateChanges();
  String? get currentEmail;
  Future<void> signIn(String email, String password);
  Future<void> register(String email, String password);
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);
}

class AuthException implements Exception {
  AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth])
    : _auth = auth ?? FirebaseAuth.instance;
  final FirebaseAuth _auth;

  @override
  Stream<String?> authStateChanges() =>
      _auth.authStateChanges().map((user) => user?.email);

  @override
  String? get currentEmail => _auth.currentUser?.email;

  Future<void> _perform(Future<void> Function() operation) async {
    try {
      await operation();
    } on FirebaseAuthException catch (error) {
      throw AuthException(messageFor(error.code));
    }
  }

  @override
  Future<void> signIn(String email, String password) => _perform(() async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  });

  @override
  Future<void> register(String email, String password) => _perform(() async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  });

  @override
  Future<void> signOut() => _perform(_auth.signOut);

  @override
  Future<void> sendPasswordReset(String email) => _perform(() async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      // Respons reset tidak mengungkap apakah suatu email memiliki akun.
      if (error.code != 'user-not-found') rethrow;
    }
  });

  static String messageFor(String code) => switch (code) {
    'invalid-email' => 'Format email tidak valid.',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Email atau password salah.',
    'user-disabled' => 'Akun ini dinonaktifkan.',
    'operation-not-allowed' =>
      'Login email/password belum diaktifkan di Firebase Console.',
    'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
    'weak-password' => 'Password terlalu lemah (minimal 6 karakter).',
    'too-many-requests' =>
      'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.',
    'network-request-failed' => 'Tidak ada koneksi internet.',
    _ => 'Terjadi kesalahan ($code).',
  };
}
