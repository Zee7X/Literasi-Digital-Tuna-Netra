/// Peran pengelola Studio.
///
/// * [utama]: hak akses penuh, termasuk mengelola tim.
/// * [operator]: mengelola seluruh katalog literatur.
/// * [kontributor]: menambah dan mengubah literatur buatannya sendiri.
enum PeranPengelola {
  utama('Admin Utama'),
  operator('Operator'),
  kontributor('Kontributor');

  const PeranPengelola(this.label);
  final String label;

  static PeranPengelola parse(String? value) => PeranPengelola.values.firstWhere(
    (p) => p.name == value,
    orElse: () => PeranPengelola.kontributor,
  );
}

enum JenisKelamin {
  lakiLaki('Laki - Laki'),
  perempuan('Perempuan');

  const JenisKelamin(this.label);
  final String label;

  static JenisKelamin? parse(String? value) {
    for (final j in JenisKelamin.values) {
      if (j.name == value) return j;
    }
    return null;
  }
}

class Pengelola {
  const Pengelola({
    required this.id,
    required this.nama,
    required this.email,
    required this.peran,
    this.noHp,
    this.jenisKelamin,
    this.avatarPath,
    this.avatarUrl,
  });

  final String id;
  final String nama;
  final String email;
  final PeranPengelola peran;
  final String? noHp;
  final JenisKelamin? jenisKelamin;
  final String? avatarPath;
  final String? avatarUrl;

  bool get isUtama => peran == PeranPengelola.utama;

  /// Inisial dua huruf untuk avatar ("Zee Rizick" -> "ZR").
  String get inisial {
    final parts = nama.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final p = parts.first;
      return p.substring(0, p.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  factory Pengelola.fromMap(
    Map<String, dynamic> map, {
    String? Function(String? path)? avatarUrlOf,
  }) {
    final avatar = map['avatar_path'] as String?;
    return Pengelola(
      id: map['id'] as String,
      nama: map['nama'] as String? ?? '',
      email: map['email'] as String? ?? '',
      peran: PeranPengelola.parse(map['peran'] as String?),
      noHp: map['no_hp'] as String?,
      jenisKelamin: JenisKelamin.parse(map['jenis_kelamin'] as String?),
      avatarPath: avatar,
      avatarUrl: avatarUrlOf?.call(avatar),
    );
  }

  Pengelola copyWith({
    String? nama,
    String? email,
    PeranPengelola? peran,
    String? noHp,
    JenisKelamin? jenisKelamin,
    String? avatarPath,
    String? avatarUrl,
    bool clearAvatar = false,
  }) => Pengelola(
    id: id,
    nama: nama ?? this.nama,
    email: email ?? this.email,
    peran: peran ?? this.peran,
    noHp: noHp ?? this.noHp,
    jenisKelamin: jenisKelamin ?? this.jenisKelamin,
    avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
    avatarUrl: clearAvatar ? null : (avatarUrl ?? this.avatarUrl),
  );
}

class PengelolaDraft {
  const PengelolaDraft({
    required this.nama,
    required this.email,
    required this.noHp,
    required this.jenisKelamin,
    required this.peran,
    this.password,
  });

  final String nama;
  final String email;
  final String noHp;
  final JenisKelamin jenisKelamin;
  final PeranPengelola peran;
  final String? password;
}
