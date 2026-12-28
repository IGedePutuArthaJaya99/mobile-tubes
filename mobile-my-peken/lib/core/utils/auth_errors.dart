import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Mengubah error Firebase Auth menjadi pesan yang mudah dipahami pengguna.
String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-email' => 'Format email tidak valid.',
      'user-disabled' => 'Akun ini telah dinonaktifkan. Hubungi Admin MyPeken.',
      'user-not-found' => 'Email belum terdaftar. Silakan daftar terlebih dahulu.',
      'wrong-password' || 'invalid-credential' => 'Email atau password salah.',
      'email-already-in-use' =>
        'Email sudah terdaftar. Silakan masuk atau tautkan akun Google.',
      'weak-password' => 'Password terlalu lemah. Gunakan minimal 6 karakter.',
      'account-exists-with-different-credential' =>
        'Email ini sudah terdaftar dengan metode lain. Masuk dengan metode awal, lalu tautkan Google di menu Akun.',
      'credential-already-in-use' =>
        'Akun Google ini sudah terhubung dengan akun lain.',
      'popup-closed-by-user' || 'popup-blocked' =>
        'Popup Google ditutup atau diblokir browser. Izinkan popup lalu coba lagi.',
      'network-request-failed' =>
        'Gagal terhubung ke server. Periksa koneksi internet kamu.',
      'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi beberapa saat.',
      'operation-not-allowed' =>
        'Metode login belum diaktifkan di Firebase Console.',
      'requires-recent-login' => 'Sesi terlalu lama. Silakan masuk ulang.',
      _ => error.message ?? 'Gagal memproses autentikasi. Coba lagi.',
    };
  }
  if (error is GoogleSignInException) {
    return switch (error.code) {
      GoogleSignInExceptionCode.canceled ||
      GoogleSignInExceptionCode.interrupted => 'Login Google dibatalkan.',
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError =>
        'Konfigurasi Google Sign-In belum tepat. Periksa SHA-1 / client ID di Firebase Console.',
      _ => 'Gagal masuk dengan Google. Coba lagi.',
    };
  }
  if (error is FirebaseException) {
    return switch (error.code) {
      'permission-denied' => 'Akses database ditolak. Hubungi Admin MyPeken.',
      'unavailable' => 'Layanan database sedang tidak tersedia. Coba lagi.',
      _ => 'Gagal mengakses database (${error.code}). '
          '${error.message ?? 'Silakan coba lagi.'}',
    };
  }
  return 'Gagal terhubung ke server. Periksa koneksi internet kamu.';
}
