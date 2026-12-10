import 'dart:async';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/literatur.dart';
import '../models/pengelola.dart';
import '../repositories.dart';

/// Nama bucket dan tabel. Harus sama dengan `supabase/migrations`.
abstract final class SupabaseNames {
  static const literatur = 'literatur';
  static const pengelola = 'pengelola';
  static const covers = 'covers';
  static const audio = 'audio';
  static const avatars = 'avatars';
}

AppException _mapError(Object error) {
  if (error is AppException) return error;
  if (error is AuthException) {
    final code = error.code ?? '';
    if (code == 'invalid_credentials' || error.statusCode == '400') {
      return const AppException('Surel atau kata sandi salah.');
    }
    if (code == 'over_request_rate_limit' || error.statusCode == '429') {
      return const AppException('Terlalu banyak percobaan. Tunggu beberapa menit lalu coba lagi.');
    }
    return AppException(error.message);
  }
  if (error is PostgrestException) {
    if (error.code == '42501') {
      return const AppException('Akun Anda tidak memiliki izin untuk tindakan ini.');
    }
    return AppException('Gagal menyimpan data: ${error.message}');
  }
  if (error is StorageException) {
    return AppException('Gagal mengunggah berkas: ${error.message}');
  }
  if (error is FunctionException) {
    final details = error.details;
    if (details is Map && details['error'] is String) {
      return AppException(details['error'] as String);
    }
    return const AppException('Layanan pengelola sedang bermasalah.');
  }
  return const AppException('Tidak dapat terhubung ke server. Periksa koneksi internet Anda.');
}

Future<T> _guard<T>(Future<T> Function() run) async {
  try {
    return await run();
  } catch (e) {
    throw _mapError(e);
  }
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);
  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  String? get currentEmail => _client.auth.currentUser?.email;

  @override
  Stream<String?> get userIdChanges =>
      _client.auth.onAuthStateChange.map((s) => s.session?.user.id).distinct();

  @override
  Future<void> signIn({required String email, required String password}) => _guard(() async {
    await _client.auth.signInWithPassword(email: email.trim(), password: password);
  });

  @override
  Future<void> signOut() => _guard(() => _client.auth.signOut());

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _client.auth.resetPasswordForEmail(email.trim()));

  @override
  Future<void> changePassword({required String currentPassword, required String newPassword}) =>
      _guard(() async {
        final email = currentEmail;
        if (email == null) {
          throw const AppException('Sesi berakhir. Silakan masuk lagi.');
        }
        // Verifikasi ulang kata sandi lama sebelum mengganti.
        try {
          await _client.auth.signInWithPassword(email: email, password: currentPassword);
        } on AuthException {
          throw const AppException('Kata sandi lama tidak sesuai.');
        }
        await _client.auth.updateUser(UserAttributes(password: newPassword));
      });
}

class SupabaseLiteraturRepository implements LiteraturRepository {
  SupabaseLiteraturRepository(this._client);
  final SupabaseClient _client;

  String? _coverUrl(String? path) => path == null || path.isEmpty
      ? null
      : _client.storage.from(SupabaseNames.covers).getPublicUrl(path);

  String? _audioUrl(String? path) => path == null || path.isEmpty
      ? null
      : _client.storage.from(SupabaseNames.audio).getPublicUrl(path);

  Literatur _map(Map<String, dynamic> row) =>
      Literatur.fromMap(row, coverUrlOf: _coverUrl, audioUrlOf: _audioUrl);

  Future<String> _upload(String bucket, String id, UploadFile file) async {
    final path = '$id/${DateTime.now().millisecondsSinceEpoch}.${file.extension}';
    await _client.storage
        .from(bucket)
        .uploadBinary(
          path,
          Uint8List.fromList(file.bytes),
          fileOptions: FileOptions(contentType: file.contentType, upsert: true),
        );
    return path;
  }

  Future<void> _remove(String bucket, String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      await _client.storage.from(bucket).remove([path]);
    } catch (_) {
      // Berkas lama yang gagal dihapus tidak boleh menggagalkan penyimpanan.
    }
  }

  @override
  Future<List<Literatur>> fetchAll() => _guard(() async {
    final rows = await _client
        .from(SupabaseNames.literatur)
        .select()
        .order('urutan')
        .order('created_at');
    return rows.map(_map).toList();
  });

  @override
  Future<Literatur?> fetchById(String id) => _guard(() async {
    final row = await _client.from(SupabaseNames.literatur).select().eq('id', id).maybeSingle();
    return row == null ? null : _map(row);
  });

  @override
  Future<Literatur> create(LiteraturDraft draft, {required String createdBy}) => _guard(() async {
    final row = await _client
        .from(SupabaseNames.literatur)
        .insert({
          'judul': draft.judul,
          'narator': draft.narator,
          'kategori': draft.kategori.name,
          'ringkasan': draft.ringkasan,
          'transkrip': draft.transkrip,
          'created_by': createdBy,
        })
        .select()
        .single();
    final id = row['id'] as String;
    final patch = <String, dynamic>{};
    if (draft.cover != null) {
      patch['cover_path'] = await _upload(SupabaseNames.covers, id, draft.cover!);
    }
    if (draft.audio != null) {
      patch['audio_path'] = await _upload(SupabaseNames.audio, id, draft.audio!);
    }
    if (patch.isEmpty) return _map(row);
    final updated = await _client
        .from(SupabaseNames.literatur)
        .update(patch)
        .eq('id', id)
        .select()
        .single();
    return _map(updated);
  });

  @override
  Future<Literatur> update(Literatur current, LiteraturDraft draft) => _guard(() async {
    final patch = <String, dynamic>{
      'judul': draft.judul,
      'narator': draft.narator,
      'kategori': draft.kategori.name,
      'ringkasan': draft.ringkasan,
      'transkrip': draft.transkrip,
    };
    if (draft.cover != null) {
      patch['cover_path'] = await _upload(SupabaseNames.covers, current.id, draft.cover!);
    }
    if (draft.audio != null) {
      patch['audio_path'] = await _upload(SupabaseNames.audio, current.id, draft.audio!);
    }
    final row = await _client
        .from(SupabaseNames.literatur)
        .update(patch)
        .eq('id', current.id)
        .select()
        .single();
    if (draft.cover != null) await _remove(SupabaseNames.covers, current.coverPath);
    if (draft.audio != null) await _remove(SupabaseNames.audio, current.audioPath);
    return _map(row);
  });

  @override
  Future<void> delete(Literatur literatur) => _guard(() async {
    await _client.from(SupabaseNames.literatur).delete().eq('id', literatur.id);
    await _remove(SupabaseNames.covers, literatur.coverPath);
    await _remove(SupabaseNames.audio, literatur.audioPath);
  });
}

class SupabasePengelolaRepository implements PengelolaRepository {
  SupabasePengelolaRepository(this._client);
  final SupabaseClient _client;

  String? _avatarUrl(String? path) => path == null || path.isEmpty
      ? null
      : _client.storage.from(SupabaseNames.avatars).getPublicUrl(path);

  Pengelola _map(Map<String, dynamic> row) => Pengelola.fromMap(row, avatarUrlOf: _avatarUrl);

  @override
  Future<Pengelola?> fetchById(String id) => _guard(() async {
    final row = await _client.from(SupabaseNames.pengelola).select().eq('id', id).maybeSingle();
    return row == null ? null : _map(row);
  });

  @override
  Future<List<Pengelola>> fetchAll() => _guard(() async {
    final rows = await _client.from(SupabaseNames.pengelola).select().order('created_at');
    return rows.map(_map).toList();
  });

  @override
  Future<Pengelola> create(PengelolaDraft draft) => _guard(() async {
    // Dibuat di server (Edge Function) memakai service role, supaya sesi
    // admin yang sedang aktif tidak tergantikan oleh akun baru.
    final res = await _client.functions.invoke(
      'create-pengelola',
      body: {
        'nama': draft.nama,
        'email': draft.email.trim().toLowerCase(),
        'no_hp': draft.noHp,
        'jenis_kelamin': draft.jenisKelamin.name,
        'peran': draft.peran.name,
        'password': draft.password,
      },
    );
    final data = res.data;
    if (data is Map && data['pengelola'] is Map) {
      return _map(Map<String, dynamic>.from(data['pengelola'] as Map));
    }
    throw const AppException('Akun pengelola gagal dibuat.');
  });

  @override
  Future<Pengelola> update(Pengelola p) => _guard(() async {
    final row = await _client
        .from(SupabaseNames.pengelola)
        .update({
          'nama': p.nama,
          'no_hp': p.noHp,
          'jenis_kelamin': p.jenisKelamin?.name,
          'peran': p.peran.name,
          'avatar_path': p.avatarPath,
        })
        .eq('id', p.id)
        .select()
        .single();
    return _map(row);
  });

  @override
  Future<void> delete(String id) => _guard(() async {
    await _client.functions.invoke('delete-pengelola', body: {'id': id});
  });

  @override
  Future<Pengelola> uploadAvatar(Pengelola p, UploadFile file) => _guard(() async {
    final path = '${p.id}/${DateTime.now().millisecondsSinceEpoch}.${file.extension}';
    await _client.storage
        .from(SupabaseNames.avatars)
        .uploadBinary(
          path,
          Uint8List.fromList(file.bytes),
          fileOptions: FileOptions(contentType: file.contentType, upsert: true),
        );
    final old = p.avatarPath;
    final updated = await update(p.copyWith(avatarPath: path));
    if (old != null && old.isNotEmpty) {
      await _client.storage.from(SupabaseNames.avatars).remove([old]);
    }
    return updated;
  });

  @override
  Future<Pengelola> removeAvatar(Pengelola p) => _guard(() async {
    final old = p.avatarPath;
    final updated = await update(p.copyWith(clearAvatar: true));
    if (old != null && old.isNotEmpty) {
      await _client.storage.from(SupabaseNames.avatars).remove([old]);
    }
    return updated;
  });
}
