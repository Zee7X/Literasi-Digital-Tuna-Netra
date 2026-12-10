import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';

import '../services/settings.dart';
import '../services/tts_service.dart';

/// Pola getar yang bisa dibedakan tanpa melihat layar.
enum HapticCue {
  /// Ketukan ringan: tombol ditekan.
  tap,

  /// Dua getar pendek: berhasil (teks terbaca, QR terdeteksi, tersimpan).
  success,

  /// Satu getar panjang: gagal / perlu perhatian.
  error,
}

/// Menyampaikan panduan ke pengguna dengan cara yang tepat:
///
/// * Jika TalkBack/VoiceOver aktif, panduan dikirim sebagai pengumuman
///   aksesibilitas, supaya tidak bertabrakan dengan suara pembaca layar.
/// * Jika tidak, panduan diucapkan dengan TTS aplikasi (seperti Liditune lama),
///   kecuali pengguna mematikan panduan suara.
class Announcer {
  Announcer(this._ref);
  final Ref _ref;

  static bool get screenReaderOn =>
      WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.accessibleNavigation;

  TtsService get _tts => _ref.read(ttsProvider);

  /// Panduan antarmuka (nama layar, hasil aksi, kesalahan).
  Future<void> say(String message, {bool assertive = false}) async {
    if (message.trim().isEmpty) return;
    if (screenReaderOn) {
      final views = WidgetsBinding.instance.platformDispatcher.views;
      if (views.isEmpty) return;
      await SemanticsService.sendAnnouncement(
        views.first,
        message,
        TextDirection.ltr,
        assertiveness: assertive ? Assertiveness.assertive : Assertiveness.polite,
      );
      return;
    }
    if (!_ref.read(settingsProvider).voiceGuide) return;
    await _tts.speak(message);
  }

  Future<void> stop() => _tts.stop();

  Future<void> haptic(HapticCue cue) async {
    if (!_ref.read(settingsProvider).haptics) return;
    try {
      if (kIsWeb) {
        await HapticFeedback.mediumImpact();
        return;
      }
      final canVibrate = await Vibration.hasVibrator();
      if (!canVibrate) {
        await HapticFeedback.mediumImpact();
        return;
      }
      switch (cue) {
        case HapticCue.tap:
          await Vibration.vibrate(duration: 30);
        case HapticCue.success:
          await Vibration.vibrate(pattern: [0, 60, 90, 60]);
        case HapticCue.error:
          await Vibration.vibrate(duration: 400);
      }
    } catch (_) {
      // Getar bersifat tambahan; abaikan jika perangkat tidak mendukung.
    }
  }
}

final announcerProvider = Provider<Announcer>(Announcer.new);
