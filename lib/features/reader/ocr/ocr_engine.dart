import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ocr_engine_stub.dart'
    if (dart.library.js_interop) 'ocr_engine_web.dart'
    if (dart.library.io) 'ocr_engine_io.dart'
    as impl;

/// Mesin pengenal tulisan: ML Kit di Android/iOS, Tesseract.js di web.
abstract class OcrEngine {
  /// Mengembalikan daftar paragraf yang terbaca (kosong jika tidak ada).
  Future<List<String>> recognize(XFile image);
  void dispose();
}

final ocrEngineProvider = Provider<OcrEngine>((ref) {
  final engine = impl.createOcrEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

/// Merapikan teks hasil OCR menjadi paragraf yang enak dibacakan:
/// menyambung baris yang terpotong dan membuang baris kosong / sampah.
List<String> tidyParagraphs(Iterable<String> blocks) {
  final out = <String>[];
  for (final block in blocks) {
    final text = block
        .replaceAll(RegExp(r'-\s*\n\s*'), '') // kata terpotong tanda hubung
        .replaceAll(RegExp(r'\s*\n\s*'), ' ')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
    final letters = RegExp(r'[A-Za-z0-9]').allMatches(text).length;
    if (letters < 2) continue;
    out.add(text);
  }
  return out;
}
