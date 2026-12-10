import 'models/literatur.dart';
import 'models/pengelola.dart';

/// Kesalahan yang pesannya aman ditampilkan dan dibacakan ke pengguna.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  String? get currentUserId;
  String? get currentEmail;

  /// Memancarkan id pengguna setiap kali sesi berubah (null = keluar).
  Stream<String?> get userIdChanges;

  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);
  Future<void> changePassword({required String currentPassword, required String newPassword});
}

abstract interface class LiteraturRepository {
  Future<List<Literatur>> fetchAll();
  Future<Literatur?> fetchById(String id);
  Future<Literatur> create(LiteraturDraft draft, {required String createdBy});
  Future<Literatur> update(Literatur current, LiteraturDraft draft);
  Future<void> delete(Literatur literatur);
}

abstract interface class PengelolaRepository {
  Future<Pengelola?> fetchById(String id);
  Future<List<Pengelola>> fetchAll();

  /// Membuat akun login dan profil pengelola baru tanpa mengeluarkan
  /// sesi admin yang sedang aktif (di Supabase lewat Edge Function).
  Future<Pengelola> create(PengelolaDraft draft);
  Future<Pengelola> update(Pengelola pengelola);
  Future<void> delete(String id);
  Future<Pengelola> uploadAvatar(Pengelola pengelola, UploadFile file);
  Future<Pengelola> removeAvatar(Pengelola pengelola);
}
