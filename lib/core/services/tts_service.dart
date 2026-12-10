import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'settings.dart';

/// Rentang kata yang sedang diucapkan (offset karakter dalam teks).
typedef SpokenRange = ({int start, int end});

/// Pembungkus `flutter_tts` dengan suara Bahasa Indonesia.
class TtsService {
  TtsService(this._ref) {
    _init = _setup();
  }

  final Ref _ref;
  final _tts = FlutterTts();
  late final Future<void> _init;

  final speaking = ValueNotifier<bool>(false);
  final range = ValueNotifier<SpokenRange?>(null);
  Completer<bool>? _utterance;

  /// Suara Bahasa Indonesia tersedia di perangkat.
  bool indonesianAvailable = true;

  Future<void> _setup() async {
    try {
      await _tts.awaitSpeakCompletion(false);
      final available = await _tts.isLanguageAvailable('id-ID');
      indonesianAvailable = available == true || available == 1;
      await _tts.setLanguage('id-ID');
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        // Tetap terdengar walau sakelar senyap iPhone aktif.
        await _tts.setSharedInstance(true);
        await _tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [
          IosTextToSpeechAudioCategoryOptions.duckOthers,
          IosTextToSpeechAudioCategoryOptions.interruptSpokenAudioAndMixWithOthers,
        ]);
      }
    } catch (e) {
      debugPrint('TTS setup gagal: $e');
    }
    _tts.setStartHandler(() => speaking.value = true);
    _tts.setCompletionHandler(() => _finish(true));
    _tts.setCancelHandler(() => _finish(false));
    _tts.setErrorHandler((_) => _finish(false));
    _tts.setProgressHandler((text, start, end, word) {
      range.value = (start: start, end: end);
    });
  }

  void _finish(bool completed) {
    speaking.value = false;
    range.value = null;
    final c = _utterance;
    _utterance = null;
    if (c != null && !c.isCompleted) c.complete(completed);
  }

  /// Nilai `setSpeechRate` berbeda per platform: Android/web 1.0 = normal,
  /// iOS 0.5 = normal.
  double _platformRate(double relative) {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      return (0.5 * relative).clamp(0.1, 1.0);
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return (0.5 * relative).clamp(0.1, 1.0);
    }
    return relative.clamp(0.5, 2.0);
  }

  /// Mengucapkan [text]. Selesai dengan `true` jika ucapan tuntas, `false`
  /// jika dihentikan atau digantikan ucapan lain.
  Future<bool> speak(String text) async {
    await _init;
    final trimmed = text.trim();
    if (trimmed.isEmpty) return true;
    await stop();
    final completer = Completer<bool>();
    _utterance = completer;
    try {
      await _tts.setSpeechRate(_platformRate(_ref.read(settingsProvider).speechRate));
      final result = await _tts.speak(trimmed);
      if (result != 1 && result != null && !completer.isCompleted) {
        _finish(false);
      }
    } catch (e) {
      debugPrint('TTS speak gagal: $e');
      _finish(false);
    }
    return completer.future;
  }

  Future<void> stop() async {
    await _init;
    if (_utterance != null) _finish(false);
    try {
      await _tts.stop();
    } catch (_) {}
    speaking.value = false;
  }

  void dispose() {
    _tts.stop();
    speaking.dispose();
    range.dispose();
  }
}

final ttsProvider = Provider<TtsService>((ref) {
  final service = TtsService(ref);
  ref.onDispose(service.dispose);
  return service;
});
