import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Di-override di `main()` setelah [SharedPreferences] siap.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider belum di-override'),
);

class AppSettings {
  const AppSettings({
    this.speechRate = 1.0,
    this.audioSpeed = 1.0,
    this.voiceGuide = true,
    this.haptics = true,
  });

  /// Kecepatan bicara relatif (0.5 - 2.0, 1.0 = normal).
  final double speechRate;

  /// Kecepatan putar audio literatur (0.75 - 2.0).
  final double audioSpeed;

  /// Panduan suara (TTS) saat TalkBack/VoiceOver tidak aktif.
  final bool voiceGuide;

  /// Getaran sebagai umpan balik.
  final bool haptics;

  AppSettings copyWith({double? speechRate, double? audioSpeed, bool? voiceGuide, bool? haptics}) =>
      AppSettings(
        speechRate: speechRate ?? this.speechRate,
        audioSpeed: audioSpeed ?? this.audioSpeed,
        voiceGuide: voiceGuide ?? this.voiceGuide,
        haptics: haptics ?? this.haptics,
      );
}

class SettingsNotifier extends Notifier<AppSettings> {
  static const _kRate = 'speech_rate';
  static const _kAudio = 'audio_speed';
  static const _kGuide = 'voice_guide';
  static const _kHaptics = 'haptics';

  static const speechRates = [0.75, 1.0, 1.25, 1.5, 1.75, 2.0];
  static const audioSpeeds = [0.75, 1.0, 1.25, 1.5, 2.0];

  SharedPreferences get _prefs => ref.read(sharedPrefsProvider);

  @override
  AppSettings build() {
    final p = ref.watch(sharedPrefsProvider);
    return AppSettings(
      speechRate: p.getDouble(_kRate) ?? 1.0,
      audioSpeed: p.getDouble(_kAudio) ?? 1.0,
      voiceGuide: p.getBool(_kGuide) ?? true,
      haptics: p.getBool(_kHaptics) ?? true,
    );
  }

  double _step(List<double> values, double current, int direction) {
    var i = values.indexWhere((v) => (v - current).abs() < 0.01);
    if (i < 0) i = values.indexOf(1.0);
    return values[(i + direction).clamp(0, values.length - 1)];
  }

  /// Mengubah kecepatan bicara satu tingkat. Mengembalikan nilai baru.
  double stepSpeechRate(int direction) {
    final v = _step(speechRates, state.speechRate, direction);
    _prefs.setDouble(_kRate, v);
    state = state.copyWith(speechRate: v);
    return v;
  }

  double _cycle(List<double> values, double current) {
    final i = values.indexWhere((v) => (v - current).abs() < 0.01);
    return values[(i + 1) % values.length];
  }

  /// Memutar kecepatan audio ke tingkat berikutnya (kembali ke awal setelah maksimum).
  double cycleAudioSpeed() {
    final v = _cycle(audioSpeeds, state.audioSpeed);
    _prefs.setDouble(_kAudio, v);
    state = state.copyWith(audioSpeed: v);
    return v;
  }

  /// Memutar kecepatan bicara TTS ke tingkat berikutnya.
  double cycleSpeechRate() {
    final v = _cycle(speechRates, state.speechRate);
    _prefs.setDouble(_kRate, v);
    state = state.copyWith(speechRate: v);
    return v;
  }

  void setVoiceGuide(bool value) {
    _prefs.setBool(_kGuide, value);
    state = state.copyWith(voiceGuide: value);
  }

  void setHaptics(bool value) {
    _prefs.setBool(_kHaptics, value);
    state = state.copyWith(haptics: value);
  }

  // Posisi terakhir pemutaran per literatur (lanjutkan dengar).
  Duration resumePositionOf(String literaturId) =>
      Duration(milliseconds: _prefs.getInt('resume_$literaturId') ?? 0);

  void saveResumePosition(String literaturId, Duration position) =>
      _prefs.setInt('resume_$literaturId', position.inMilliseconds);

  int get lastLiteraturIndex => _prefs.getInt('last_literatur_index') ?? 0;
  set lastLiteraturIndex(int value) => _prefs.setInt('last_literatur_index', value);
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

/// Label kecepatan yang ramah dibacakan, misalnya "1,25 kali".
String speedLabel(double v) {
  final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  return '${s.replaceAll('.', ',')} kali';
}
