/// Konfigurasi build yang dibaca dari `--dart-define`.
///
/// Contoh:
/// ```
/// flutter run \
///   --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///   --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx
/// ```
///
/// Jika salah satu nilai kosong, aplikasi berjalan dalam **mode demo**:
/// data literatur contoh disimpan di memori dan login admin memakai akun demo.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  /// Publishable key (atau anon key lama). Aman berada di aplikasi karena
  /// akses data dibatasi Row Level Security. Jangan pernah memakai service role key.
  static const supabaseKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  static bool get isDemo => supabaseUrl.isEmpty || supabaseKey.isEmpty;

  /// Akun pengelola untuk mode demo.
  static const demoAdminEmail = 'utama@liditune.id';
  static const demoAdminPassword = 'liditune123';
}
