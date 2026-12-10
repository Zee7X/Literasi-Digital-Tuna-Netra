import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/env.dart';
import 'demo/demo_backend.dart';
import 'models/literatur.dart';
import 'models/pengelola.dart';
import 'repositories.dart';
import 'supabase/supabase_backend.dart';

final _demoStateProvider = Provider<DemoState>((ref) => DemoState());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (Env.isDemo) return DemoAuthRepository(ref.watch(_demoStateProvider));
  return SupabaseAuthRepository(Supabase.instance.client);
});

final literaturRepositoryProvider = Provider<LiteraturRepository>((ref) {
  if (Env.isDemo) return DemoLiteraturRepository(ref.watch(_demoStateProvider));
  return SupabaseLiteraturRepository(Supabase.instance.client);
});

final pengelolaRepositoryProvider = Provider<PengelolaRepository>((ref) {
  if (Env.isDemo) return DemoPengelolaRepository(ref.watch(_demoStateProvider));
  return SupabasePengelolaRepository(Supabase.instance.client);
});

/// Id pengguna yang sedang login (null jika belum).
final authUserIdProvider = StreamProvider<String?>((ref) async* {
  final repo = ref.watch(authRepositoryProvider);
  yield repo.currentUserId;
  yield* repo.userIdChanges;
});

/// Profil pengelola untuk sesi aktif. Null jika belum login atau akun
/// tidak terdaftar sebagai pengelola.
final currentPengelolaProvider = FutureProvider<Pengelola?>((ref) async {
  final userId = await ref.watch(authUserIdProvider.future);
  if (userId == null) return null;
  return ref.watch(pengelolaRepositoryProvider).fetchById(userId);
});

/// Katalog literatur untuk pembaca dan Studio.
final literaturListProvider = FutureProvider<List<Literatur>>((ref) {
  return ref.watch(literaturRepositoryProvider).fetchAll();
});

final pengelolaListProvider = FutureProvider<List<Pengelola>>((ref) {
  return ref.watch(pengelolaRepositoryProvider).fetchAll();
});
