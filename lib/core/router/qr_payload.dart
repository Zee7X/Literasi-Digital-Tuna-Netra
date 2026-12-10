/// Arti isi kode QR / deep link Liditune.
sealed class QrPayload {
  const QrPayload();

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  /// * `liditune://literatur/<id>` atau UUID polos -> buka & putar literatur.
  /// * `liditune://admin` -> buka login Studio (tanpa diumumkan).
  /// * selain itu -> teks biasa yang dibacakan.
  static QrPayload parse(String raw) {
    final value = raw.trim();
    final uri = Uri.tryParse(value);
    if (uri != null && uri.scheme == 'liditune') {
      // liditune://literatur/<id> -> host "literatur", path "/<id>".
      final segments = [
        if (uri.host.isNotEmpty) uri.host,
        ...uri.pathSegments.where((s) => s.isNotEmpty),
      ];
      if (segments.isNotEmpty && segments.first == 'admin') return const QrAdmin();
      if (segments.length >= 2 && segments.first == 'literatur') {
        return QrLiteratur(segments[1]);
      }
      if (segments.isEmpty) return const QrHome();
    }
    if (_uuid.hasMatch(value)) return QrLiteratur(value);
    return QrText(value);
  }
}

class QrLiteratur extends QrPayload {
  const QrLiteratur(this.id);
  final String id;
}

class QrAdmin extends QrPayload {
  const QrAdmin();
}

class QrHome extends QrPayload {
  const QrHome();
}

class QrText extends QrPayload {
  const QrText(this.text);
  final String text;
}
