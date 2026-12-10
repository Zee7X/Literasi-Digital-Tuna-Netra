import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hasil pindai terakhir: daftar paragraf.
class OcrResultNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void set(List<String> paragraphs) => state = List.unmodifiable(paragraphs);
}

final ocrResultProvider = NotifierProvider<OcrResultNotifier, List<String>>(OcrResultNotifier.new);

int wordCount(Iterable<String> paragraphs) =>
    paragraphs.fold(0, (n, p) => n + p.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length);
