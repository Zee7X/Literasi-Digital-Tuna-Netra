import 'package:camera/camera.dart';

import 'ocr_engine.dart';

OcrEngine createOcrEngine() => _UnsupportedOcrEngine();

class _UnsupportedOcrEngine implements OcrEngine {
  @override
  Future<List<String>> recognize(XFile image) async =>
      throw UnsupportedError('Pengenal tulisan tidak tersedia di platform ini.');

  @override
  void dispose() {}
}
