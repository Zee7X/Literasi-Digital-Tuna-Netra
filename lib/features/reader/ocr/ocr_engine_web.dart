import 'dart:js_interop';

import 'package:camera/camera.dart';

import 'ocr_engine.dart';

OcrEngine createOcrEngine() => _TesseractOcrEngine();

@JS('Tesseract')
external _Tesseract? get _tesseract;

extension type _Tesseract._(JSObject _) implements JSObject {
  external JSPromise<_Result> recognize(JSString image, JSString lang);
}

extension type _Result._(JSObject _) implements JSObject {
  external _Data get data;
}

extension type _Data._(JSObject _) implements JSObject {
  external JSString get text;
}

/// Tesseract.js (dimuat di `web/index.html`) dengan model Bahasa Indonesia.
class _TesseractOcrEngine implements OcrEngine {
  @override
  Future<List<String>> recognize(XFile image) async {
    final t = _tesseract;
    if (t == null) {
      throw UnsupportedError('Pengenal tulisan web belum termuat. Periksa koneksi internet.');
    }
    final result = await t.recognize(image.path.toJS, 'ind'.toJS).toDart;
    final text = result.data.text.toDart;
    return tidyParagraphs(text.split(RegExp(r'\n\s*\n')));
  }

  @override
  void dispose() {}
}
