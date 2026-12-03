import 'package:flutter_test/flutter_test.dart';
import 'package:resepku/services/auth_service.dart';

void main() {
  test('Credential errors do not disclose whether an email is registered', () {
    for (final code in [
      'invalid-credential',
      'wrong-password',
      'user-not-found',
    ]) {
      expect(
        FirebaseAuthService.messageFor(code),
        'Email atau password salah.',
      );
    }
  });

  test('Firebase errors are translated into actionable messages', () {
    expect(
      FirebaseAuthService.messageFor('invalid-email'),
      'Format email tidak valid.',
    );
    expect(
      FirebaseAuthService.messageFor('user-disabled'),
      contains('dinonaktifkan'),
    );
    expect(
      FirebaseAuthService.messageFor('operation-not-allowed'),
      contains('belum diaktifkan'),
    );
    expect(
      FirebaseAuthService.messageFor('email-already-in-use'),
      contains('sudah terdaftar'),
    );
    expect(
      FirebaseAuthService.messageFor('weak-password'),
      contains('minimal 6'),
    );
    expect(
      FirebaseAuthService.messageFor('too-many-requests'),
      contains('Terlalu banyak'),
    );
    expect(
      FirebaseAuthService.messageFor('network-request-failed'),
      'Tidak ada koneksi internet.',
    );
    expect(
      FirebaseAuthService.messageFor('kode-baru'),
      'Terjadi kesalahan (kode-baru).',
    );
  });
}
