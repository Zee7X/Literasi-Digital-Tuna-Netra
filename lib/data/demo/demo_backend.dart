import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/config/env.dart';
import '../models/literatur.dart';
import '../models/pengelola.dart';
import '../repositories.dart';

/// Penyimpanan berkas unggahan mode demo (hanya di memori).
///
/// URL berbentuk `demo://blob/<key>` dan dibaca oleh widget gambar dan
/// pemutar audio.
class DemoBlobs {
  DemoBlobs._();
  static final instance = DemoBlobs._();

  final _blobs = <String, Uint8List>{};
  var _counter = 0;

  String put(List<int> bytes, String ext) {
    final key = '${DateTime.now().microsecondsSinceEpoch}_${_counter++}.$ext';
    _blobs[key] = Uint8List.fromList(bytes);
    return 'demo://blob/$key';
  }

  Uint8List? get(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'demo') return null;
    return _blobs[uri.pathSegments.isEmpty ? '' : uri.pathSegments.last];
  }

  void remove(String? url) {
    if (url == null) return;
    final uri = Uri.tryParse(url);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      _blobs.remove(uri.pathSegments.last);
    }
  }

  static bool isDemoUrl(String? url) => url != null && url.startsWith('demo://');
}

/// Data bersama mode demo. Literatur diisi dari `assets/seed/literatur.json`
/// (sama dengan `supabase/seed.sql`). Perubahan hanya bertahan selama
/// aplikasi berjalan.
class DemoState {
  static const latency = Duration(milliseconds: 350);

  final authController = StreamController<String?>.broadcast();
  String? userId;
  List<Literatur>? literatur;
  final passwords = <String, String>{};
  late final Map<String, Pengelola> pengelola = {
    for (final p in [
      const Pengelola(
        id: 'demo-utama',
        nama: 'Zahra Rahmawati',
        email: Env.demoAdminEmail,
        peran: PeranPengelola.utama,
        noHp: '081234567890',
        jenisKelamin: JenisKelamin.perempuan,
      ),
      const Pengelola(
        id: 'demo-operator',
        nama: 'Andi Nugraha',
        email: 'katalog@liditune.id',
        peran: PeranPengelola.operator,
        noHp: '081298765432',
        jenisKelamin: JenisKelamin.lakiLaki,
      ),
      const Pengelola(
        id: 'demo-kontributor',
        nama: 'Maya Sari',
        email: 'audio@liditune.id',
        peran: PeranPengelola.kontributor,
        noHp: '081311112222',
        jenisKelamin: JenisKelamin.perempuan,
      ),
    ])
      p.id: p,
  };

  Future<List<Literatur>> load() async {
    if (literatur != null) return literatur!;
    final raw = await rootBundle.loadString('assets/seed/literatur.json');
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    literatur = [
      for (final m in list) Literatur.fromMap({...m, 'created_by': 'demo-utama'}),
    ];
    return literatur!;
  }

  String passwordOf(String email) => passwords[email] ?? Env.demoAdminPassword;
}

class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(this._s);
  final DemoState _s;

  @override
  String? get currentUserId => _s.userId;

  @override
  String? get currentEmail => _s.pengelola[_s.userId]?.email;

  @override
  Stream<String?> get userIdChanges => _s.authController.stream;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(DemoState.latency);
    final user = _s.pengelola.values
        .where((p) => p.email.toLowerCase() == email.trim().toLowerCase())
        .firstOrNull;
    if (user == null || _s.passwordOf(user.email) != password) {
      throw const AppException('Surel atau kata sandi salah.');
    }
    _s.userId = user.id;
    _s.authController.add(_s.userId);
  }

  @override
  Future<void> signOut() async {
    _s.userId = null;
    _s.authController.add(null);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(DemoState.latency);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(DemoState.latency);
    final email = currentEmail;
    if (email == null) throw const AppException('Sesi berakhir. Silakan masuk lagi.');
    if (_s.passwordOf(email) != currentPassword) {
      throw const AppException('Kata sandi lama tidak sesuai.');
    }
    _s.passwords[email] = newPassword;
  }
}

class DemoLiteraturRepository implements LiteraturRepository {
  DemoLiteraturRepository(this._s);
  final DemoState _s;

  @override
  Future<List<Literatur>> fetchAll() async {
    await Future<void>.delayed(DemoState.latency);
    final list = [...await _s.load()]..sort((a, b) => a.urutan.compareTo(b.urutan));
    return list;
  }

  @override
  Future<Literatur?> fetchById(String id) async {
    final list = await _s.load();
    return list.where((l) => l.id == id).firstOrNull;
  }

  @override
  Future<Literatur> create(LiteraturDraft draft, {required String createdBy}) async {
    await Future<void>.delayed(DemoState.latency);
    final list = await _s.load();
    final next = list.fold<int>(0, (m, l) => l.urutan > m ? l.urutan : m) + 1;
    final item = Literatur(
      id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
      judul: draft.judul,
      narator: draft.narator,
      kategori: draft.kategori,
      urutan: next,
      ringkasan: draft.ringkasan,
      transkrip: draft.transkrip,
      coverUrl: draft.cover == null
          ? null
          : DemoBlobs.instance.put(draft.cover!.bytes, draft.cover!.extension),
      audioUrl: draft.audio == null
          ? null
          : DemoBlobs.instance.put(draft.audio!.bytes, draft.audio!.extension),
      createdBy: createdBy,
      createdAt: DateTime.now(),
    );
    list.add(item);
    return item;
  }

  @override
  Future<Literatur> update(Literatur current, LiteraturDraft draft) async {
    await Future<void>.delayed(DemoState.latency);
    final list = await _s.load();
    String? cover = current.coverUrl;
    String? audio = current.audioUrl;
    if (draft.cover != null) {
      DemoBlobs.instance.remove(cover);
      cover = DemoBlobs.instance.put(draft.cover!.bytes, draft.cover!.extension);
    }
    if (draft.audio != null) {
      DemoBlobs.instance.remove(audio);
      audio = DemoBlobs.instance.put(draft.audio!.bytes, draft.audio!.extension);
    }
    final updated = current.copyWith(
      judul: draft.judul,
      narator: draft.narator,
      kategori: draft.kategori,
      ringkasan: draft.ringkasan,
      transkrip: draft.transkrip,
      coverUrl: cover,
      audioUrl: audio,
    );
    final i = list.indexWhere((l) => l.id == current.id);
    if (i >= 0) list[i] = updated;
    return updated;
  }

  @override
  Future<void> delete(Literatur literatur) async {
    await Future<void>.delayed(DemoState.latency);
    final list = await _s.load();
    list.removeWhere((l) => l.id == literatur.id);
    DemoBlobs.instance
      ..remove(literatur.coverUrl)
      ..remove(literatur.audioUrl);
  }
}

class DemoPengelolaRepository implements PengelolaRepository {
  DemoPengelolaRepository(this._s);
  final DemoState _s;

  @override
  Future<Pengelola?> fetchById(String id) async => _s.pengelola[id];

  @override
  Future<List<Pengelola>> fetchAll() async {
    await Future<void>.delayed(DemoState.latency);
    return _s.pengelola.values.toList();
  }

  @override
  Future<Pengelola> create(PengelolaDraft draft) async {
    await Future<void>.delayed(DemoState.latency);
    final email = draft.email.trim().toLowerCase();
    if (_s.pengelola.values.any((p) => p.email.toLowerCase() == email)) {
      throw const AppException('Surel ini sudah terdaftar sebagai pengelola.');
    }
    final p = Pengelola(
      id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
      nama: draft.nama,
      email: email,
      peran: draft.peran,
      noHp: draft.noHp,
      jenisKelamin: draft.jenisKelamin,
    );
    _s.pengelola[p.id] = p;
    if (draft.password != null) _s.passwords[email] = draft.password!;
    return p;
  }

  @override
  Future<Pengelola> update(Pengelola pengelola) async {
    await Future<void>.delayed(DemoState.latency);
    _s.pengelola[pengelola.id] = pengelola;
    return pengelola;
  }

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(DemoState.latency);
    if (id == _s.userId) {
      throw const AppException('Anda tidak bisa menghapus akun yang sedang dipakai.');
    }
    _s.pengelola.remove(id);
  }

  @override
  Future<Pengelola> uploadAvatar(Pengelola pengelola, UploadFile file) async {
    DemoBlobs.instance.remove(pengelola.avatarUrl);
    final url = DemoBlobs.instance.put(file.bytes, file.extension);
    return update(pengelola.copyWith(avatarUrl: url));
  }

  @override
  Future<Pengelola> removeAvatar(Pengelola pengelola) async {
    DemoBlobs.instance.remove(pengelola.avatarUrl);
    return update(pengelola.copyWith(clearAvatar: true));
  }
}
