enum KategoriLiteratur {
  dasar('Dasar'),
  teknologi('Teknologi'),
  umum('Umum');

  const KategoriLiteratur(this.label);
  final String label;

  static KategoriLiteratur parse(String? value) => KategoriLiteratur.values.firstWhere(
    (k) => k.name == value,
    orElse: () => KategoriLiteratur.umum,
  );
}

/// Satu buku suara / bab literatur.
///
/// [transkrip] wajib ada agar konten tetap bisa dibacakan TTS saat audio
/// belum diunggah atau gagal dimuat, dan sebagai alternatif teks untuk
/// pengguna low vision (WCAG 1.2.1 - alternatif untuk media audio).
class Literatur {
  const Literatur({
    required this.id,
    required this.judul,
    required this.narator,
    required this.kategori,
    required this.urutan,
    this.ringkasan = '',
    this.transkrip = '',
    this.coverPath,
    this.coverUrl,
    this.audioPath,
    this.audioUrl,
    this.durasiDetik,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String judul;
  final String narator;
  final KategoriLiteratur kategori;
  final int urutan;
  final String ringkasan;
  final String transkrip;
  final String? coverPath;
  final String? coverUrl;
  final String? audioPath;
  final String? audioUrl;
  final int? durasiDetik;
  final String? createdBy;
  final DateTime? createdAt;

  bool get hasAudio => audioUrl != null && audioUrl!.isNotEmpty;

  /// Label pendek "BAB 01" untuk kartu dan pita.
  String get babLabel => 'BAB ${urutan.toString().padLeft(2, '0')}';

  /// Payload QR yang dicetak pada sampul buku fisik.
  String get qrPayload => 'liditune://literatur/$id';

  factory Literatur.fromMap(
    Map<String, dynamic> map, {
    String? Function(String? path)? coverUrlOf,
    String? Function(String? path)? audioUrlOf,
  }) {
    final cover = map['cover_path'] as String?;
    final audio = map['audio_path'] as String?;
    return Literatur(
      id: map['id'] as String,
      judul: map['judul'] as String? ?? '',
      narator: map['narator'] as String? ?? '',
      kategori: KategoriLiteratur.parse(map['kategori'] as String?),
      urutan: (map['urutan'] as num?)?.toInt() ?? 0,
      ringkasan: map['ringkasan'] as String? ?? '',
      transkrip: map['transkrip'] as String? ?? '',
      coverPath: cover,
      coverUrl: coverUrlOf?.call(cover),
      audioPath: audio,
      audioUrl: audioUrlOf?.call(audio),
      durasiDetik: (map['durasi_detik'] as num?)?.toInt(),
      createdBy: map['created_by'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? ''),
    );
  }

  Literatur copyWith({
    String? judul,
    String? narator,
    KategoriLiteratur? kategori,
    int? urutan,
    String? ringkasan,
    String? transkrip,
    String? coverPath,
    String? coverUrl,
    String? audioPath,
    String? audioUrl,
    int? durasiDetik,
  }) => Literatur(
    id: id,
    judul: judul ?? this.judul,
    narator: narator ?? this.narator,
    kategori: kategori ?? this.kategori,
    urutan: urutan ?? this.urutan,
    ringkasan: ringkasan ?? this.ringkasan,
    transkrip: transkrip ?? this.transkrip,
    coverPath: coverPath ?? this.coverPath,
    coverUrl: coverUrl ?? this.coverUrl,
    audioPath: audioPath ?? this.audioPath,
    audioUrl: audioUrl ?? this.audioUrl,
    durasiDetik: durasiDetik ?? this.durasiDetik,
    createdBy: createdBy,
    createdAt: createdAt,
  );
}

/// Berkas yang dipilih admin untuk diunggah (aman untuk web dan mobile).
class UploadFile {
  const UploadFile({required this.bytes, required this.fileName, required this.contentType});

  final List<int> bytes;
  final String fileName;
  final String contentType;

  String get extension {
    final dot = fileName.lastIndexOf('.');
    return dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  }
}

/// Data form tambah / ubah literatur.
class LiteraturDraft {
  const LiteraturDraft({
    required this.judul,
    required this.narator,
    required this.kategori,
    this.ringkasan = '',
    this.transkrip = '',
    this.cover,
    this.audio,
  });

  final String judul;
  final String narator;
  final KategoriLiteratur kategori;
  final String ringkasan;
  final String transkrip;
  final UploadFile? cover;
  final UploadFile? audio;
}
