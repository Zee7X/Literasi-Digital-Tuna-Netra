import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'ocr_engine.dart';

OcrEngine createOcrEngine() => _MlKitOcrEngine();

/// ML Kit berjalan di perangkat (offline) dengan model huruf Latin,
/// yang mencakup Bahasa Indonesia.
class _MlKitOcrEngine implements OcrEngine {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  @override
  Future<List<String>> recognize(XFile image) async {
    final result = await _recognizer.processImage(InputImage.fromFilePath(image.path));
    // Urutkan blok dari atas ke bawah, lalu kiri ke kanan, sesuai urutan baca.
    final blocks = [...result.blocks]
      ..sort((a, b) {
        final dy = a.boundingBox.top - b.boundingBox.top;
        if (dy.abs() > 24) return dy.sign.toInt();
        return (a.boundingBox.left - b.boundingBox.left).sign.toInt();
      });
    return tidyParagraphs(blocks.map((b) => b.text));
  }

  @override
  void dispose() => _recognizer.close();
}
