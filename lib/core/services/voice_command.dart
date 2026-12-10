import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Perintah suara yang dikenali Liditune.
enum VoiceCommand {
  bacaTulisan,
  literatur,
  pindaiQr,
  beranda,
  status,
  putar,
  berikutnya,
  sebelumnya,
  maju,
  mundur,
  lebihCepat,
  lebihLambat,
  bantuan,
}

/// Daftar perintah untuk dibacakan sebagai bantuan.
const voiceCommandHelp =
    'Perintah yang bisa diucapkan: baca tulisan, literatur, pindai QR, status, '
    'putar atau jeda, berikutnya, sebelumnya, maju, mundur, '
    'bicara lebih cepat, bicara lebih lambat, dan beranda.';

/// Mencocokkan kalimat bebas ke perintah, misalnya
/// "tolong bacakan tulisan" -> [VoiceCommand.bacaTulisan].
VoiceCommand? parseVoiceCommand(String raw) {
  final t = raw.toLowerCase();
  bool has(List<String> words) => words.any(t.contains);

  if (has(['lebih cepat', 'percepat', 'cepatkan'])) return VoiceCommand.lebihCepat;
  if (has(['lebih lambat', 'perlambat', 'pelan'])) return VoiceCommand.lebihLambat;
  if (has(['qr', 'kode', 'barcode', 'kyu'])) return VoiceCommand.pindaiQr;
  if (has(['tulisan', 'kamera', 'potret', 'foto', 'baca halaman', 'ocr'])) {
    return VoiceCommand.bacaTulisan;
  }
  if (has(['berikut', 'selanjutnya', 'lanjut', 'next'])) return VoiceCommand.berikutnya;
  if (has(['sebelum', 'kembali ke buku', 'previous'])) return VoiceCommand.sebelumnya;
  if (has(['maju'])) return VoiceCommand.maju;
  if (has(['mundur', 'ulang'])) return VoiceCommand.mundur;
  if (has(['putar', 'jeda', 'berhenti', 'stop', 'play', 'mainkan'])) {
    return VoiceCommand.putar;
  }
  if (has(['literatur', 'buku', 'audio', 'dengar'])) return VoiceCommand.literatur;
  if (has(['status', 'izin'])) return VoiceCommand.status;
  if (has(['bantuan', 'tolong', 'help', 'perintah'])) return VoiceCommand.bantuan;
  if (has(['beranda', 'menu utama', 'home'])) return VoiceCommand.beranda;
  return null;
}

class VoiceCommandService {
  final _stt = SpeechToText();
  bool? _ready;
  String? _localeId;

  Future<bool> _ensureReady() async {
    if (_ready != null) return _ready!;
    try {
      _ready = await _stt.initialize(onError: (e) => debugPrint('STT: $e'));
      if (_ready!) {
        final locales = await _stt.locales();
        _localeId = locales
            .map((l) => l.localeId)
            .firstWhere((id) => id.toLowerCase().startsWith('id'), orElse: () => 'id_ID');
      }
    } catch (e) {
      debugPrint('STT init gagal: $e');
      _ready = false;
    }
    return _ready!;
  }

  bool get isListening => _stt.isListening;

  /// Mendengarkan satu kalimat. Mengembalikan teks yang dikenali,
  /// `null` jika pengenalan suara tidak tersedia atau tidak ada ucapan.
  Future<String?> listenOnce() async {
    if (!await _ensureReady()) return null;
    String? finalWords;
    var lastWords = '';
    await _stt.listen(
      onResult: (r) {
        lastWords = r.recognizedWords;
        if (r.finalResult) finalWords = r.recognizedWords;
      },
      listenOptions: SpeechListenOptions(
        localeId: _localeId,
        listenFor: const Duration(seconds: 6),
        pauseFor: const Duration(seconds: 2),
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      ),
    );
    // Tunggu sampai sesi dengar selesai.
    for (var i = 0; i < 80; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      if (finalWords != null || !_stt.isListening) break;
    }
    if (_stt.isListening) await _stt.stop();
    final words = (finalWords ?? lastWords).trim();
    return words.isEmpty ? null : words;
  }

  Future<void> cancel() => _stt.cancel();
}

final voiceCommandProvider = Provider<VoiceCommandService>((ref) => VoiceCommandService());
