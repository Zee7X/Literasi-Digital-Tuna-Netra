// StreamAudioSource dan LockCachingAudioSource masih berlabel eksperimental
// di just_audio, tetapi stabil dipakai untuk audio lokal & cache offline.
// ignore_for_file: experimental_member_use

import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../../core/a11y/announcer.dart';
import '../../../core/services/settings.dart';
import '../../../core/services/tts_service.dart';
import '../../../data/demo/demo_backend.dart';
import '../../../data/models/literatur.dart';

enum PlaybackMode { audio, narasi }

class PlayerState {
  const PlayerState({
    this.item,
    this.mode = PlaybackMode.audio,
    this.loading = false,
    this.playing = false,
    this.position = Duration.zero,
    this.duration,
    this.downloadProgress,
    this.paragraph = 0,
    this.paragraphCount = 0,
    this.error,
  });

  final Literatur? item;
  final PlaybackMode mode;
  final bool loading;
  final bool playing;
  final Duration position;
  final Duration? duration;

  /// Progres unduhan audio 0..1 (null jika tidak diketahui / sudah tersimpan).
  final double? downloadProgress;

  /// Paragraf transkrip yang sedang / akan dibacakan (mode narasi).
  final int paragraph;
  final int paragraphCount;
  final String? error;

  PlayerState copyWith({
    Literatur? item,
    PlaybackMode? mode,
    bool? loading,
    bool? playing,
    Duration? position,
    Duration? duration,
    double? downloadProgress,
    bool clearProgress = false,
    int? paragraph,
    int? paragraphCount,
    String? error,
    bool clearError = false,
  }) => PlayerState(
    item: item ?? this.item,
    mode: mode ?? this.mode,
    loading: loading ?? this.loading,
    playing: playing ?? this.playing,
    position: position ?? this.position,
    duration: duration ?? this.duration,
    downloadProgress: clearProgress ? null : (downloadProgress ?? this.downloadProgress),
    paragraph: paragraph ?? this.paragraph,
    paragraphCount: paragraphCount ?? this.paragraphCount,
    error: clearError ? null : (error ?? this.error),
  );
}

/// Sumber audio dari byte di memori (berkas unggahan mode demo).
class _BytesAudioSource extends StreamAudioSource {
  _BytesAudioSource(this._bytes, {super.tag});
  final Uint8List _bytes;

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    start ??= 0;
    end ??= _bytes.length;
    return StreamAudioResponse(
      sourceLength: _bytes.length,
      contentLength: end - start,
      offset: start,
      stream: Stream.value(_bytes.sublist(start, end)),
      contentType: 'audio/mpeg',
    );
  }
}

/// Pemutar literatur tunggal untuk seluruh aplikasi.
///
/// Memutar audio narasi jika tersedia (dengan kontrol di layar kunci dan
/// cache offline), dan otomatis membacakan transkrip dengan TTS jika audio
/// belum diunggah atau gagal dimuat.
class LiteraturPlayer extends Notifier<PlayerState> {
  final _audio = AudioPlayer();
  final _subs = <StreamSubscription<dynamic>>[];
  List<String> _paragraphs = const [];
  int _narasiSession = 0;
  DateTime _lastSave = DateTime.fromMillisecondsSinceEpoch(0);

  TtsService get _tts => ref.read(ttsProvider);
  SettingsNotifier get _settings => ref.read(settingsProvider.notifier);

  @override
  PlayerState build() {
    _subs.addAll([
      _audio.playerStateStream.listen((s) {
        if (state.mode != PlaybackMode.audio) return;
        final done = s.processingState == ProcessingState.completed;
        state = state.copyWith(
          playing: s.playing && !done,
          loading:
              s.processingState == ProcessingState.loading ||
              s.processingState == ProcessingState.buffering,
        );
        if (done) _onAudioCompleted();
      }),
      _audio.positionStream.listen((p) {
        if (state.mode != PlaybackMode.audio) return;
        state = state.copyWith(position: p);
        _maybeSave(p);
      }),
      _audio.durationStream.listen((d) {
        if (d != null && state.mode == PlaybackMode.audio) {
          state = state.copyWith(duration: d);
        }
      }),
    ]);
    _configureSession();
    ref.onDispose(() {
      for (final s in _subs) {
        s.cancel();
      }
      _audio.dispose();
    });
    return const PlayerState();
  }

  Future<void> _configureSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
    } catch (_) {}
  }

  void _maybeSave(Duration p) {
    final item = state.item;
    if (item == null) return;
    final now = DateTime.now();
    if (now.difference(_lastSave) < const Duration(seconds: 5)) return;
    _lastSave = now;
    _settings.saveResumePosition(item.id, p);
  }

  static List<String> paragraphsOf(Literatur item) {
    final source = item.transkrip.trim().isNotEmpty ? item.transkrip : item.ringkasan;
    final parts = source
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.replaceAll('\n', ' ').trim())
        .where((p) => p.isNotEmpty)
        .toList();
    return parts.isEmpty ? ['${item.judul}. Belum ada isi bacaan.'] : parts;
  }

  /// Menyiapkan literatur. Jika [autoplay], langsung diputar setelah siap.
  Future<void> load(Literatur item, {bool autoplay = false}) async {
    if (state.item?.id == item.id && state.error == null) {
      if (autoplay && !state.playing) await toggle();
      return;
    }
    await stop();
    _paragraphs = paragraphsOf(item);
    state = PlayerState(
      item: item,
      mode: item.hasAudio ? PlaybackMode.audio : PlaybackMode.narasi,
      loading: item.hasAudio,
      paragraphCount: _paragraphs.length,
    );
    if (!item.hasAudio) {
      if (autoplay) await toggle();
      return;
    }
    try {
      final source = _sourceFor(item);
      final resume = _settings.resumePositionOf(item.id);
      await _audio.setAudioSource(source, initialPosition: resume);
      await _audio.setSpeed(ref.read(settingsProvider).audioSpeed);
      state = state.copyWith(loading: false, position: resume);
      if (autoplay) unawaited(_audio.play());
    } catch (e) {
      debugPrint('Audio gagal dimuat: $e');
      if (state.item?.id != item.id) return;
      state = state.copyWith(
        mode: PlaybackMode.narasi,
        loading: false,
        clearProgress: true,
        error: 'Audio gagal dimuat. Transkrip dibacakan dengan suara perangkat.',
      );
      await ref.read(announcerProvider).say(state.error!);
      if (autoplay) await toggle();
    }
  }

  AudioSource _sourceFor(Literatur item) {
    final tag = MediaItem(
      id: item.id,
      title: item.judul,
      artist: item.narator,
      album: 'Liditune · ${item.babLabel}',
      artUri: item.coverUrl == null || DemoBlobs.isDemoUrl(item.coverUrl)
          ? null
          : Uri.parse(item.coverUrl!),
    );
    final url = item.audioUrl!;
    final bytes = DemoBlobs.instance.get(url);
    if (bytes != null) return _BytesAudioSource(bytes, tag: tag);
    final uri = Uri.parse(url);
    if (kIsWeb) return AudioSource.uri(uri, tag: tag);
    // Cache ke penyimpanan perangkat agar bisa didengar ulang tanpa kuota.
    final caching = LockCachingAudioSource(uri, tag: tag);
    _subs.add(
      caching.downloadProgressStream.listen((p) {
        if (state.item?.id != item.id) return;
        state = p >= 1 ? state.copyWith(clearProgress: true) : state.copyWith(downloadProgress: p);
      }),
    );
    return caching;
  }

  /// Putar / jeda.
  Future<void> toggle() async {
    final item = state.item;
    if (item == null) return;
    if (state.mode == PlaybackMode.audio) {
      if (_audio.playing) {
        await _audio.pause();
        _settings.saveResumePosition(item.id, _audio.position);
      } else {
        if (_audio.processingState == ProcessingState.completed) {
          await _audio.seek(Duration.zero);
        }
        unawaited(_audio.play());
      }
      return;
    }
    if (state.playing) {
      _narasiSession++;
      await _tts.stop();
      state = state.copyWith(playing: false);
    } else {
      unawaited(_runNarasi());
    }
  }

  Future<void> _runNarasi() async {
    final session = ++_narasiSession;
    if (state.paragraph >= _paragraphs.length) state = state.copyWith(paragraph: 0);
    state = state.copyWith(playing: true);
    while (session == _narasiSession && state.paragraph < _paragraphs.length) {
      final ok = await _tts.speak(_paragraphs[state.paragraph]);
      if (session != _narasiSession) return;
      if (!ok) {
        state = state.copyWith(playing: false);
        return;
      }
      state = state.copyWith(paragraph: state.paragraph + 1);
    }
    if (session == _narasiSession) {
      state = state.copyWith(playing: false, paragraph: 0);
      await ref.read(announcerProvider).say('Bab selesai dibacakan.');
    }
  }

  void _onAudioCompleted() {
    final item = state.item;
    if (item == null) return;
    _settings.saveResumePosition(item.id, Duration.zero);
    ref.read(announcerProvider).say('Bab selesai diputar.');
  }

  /// Maju / mundur. Mode audio: [seconds] detik. Mode narasi: satu paragraf.
  Future<String> skip(int seconds) async {
    if (state.mode == PlaybackMode.audio) {
      final d = state.duration ?? Duration.zero;
      var target = _audio.position + Duration(seconds: seconds);
      if (target < Duration.zero) target = Duration.zero;
      if (d > Duration.zero && target > d) target = d;
      await _audio.seek(target);
      return seconds > 0 ? 'Maju ${seconds.abs()} detik' : 'Mundur ${seconds.abs()} detik';
    }
    final wasPlaying = state.playing;
    _narasiSession++;
    await _tts.stop();
    final next = (state.paragraph + (seconds > 0 ? 1 : -1)).clamp(0, _paragraphs.length - 1);
    state = state.copyWith(paragraph: next, playing: false);
    if (wasPlaying) unawaited(_runNarasi());
    return 'Paragraf ${next + 1} dari ${_paragraphs.length}';
  }

  /// Mengganti kecepatan. Mengembalikan label untuk diumumkan.
  Future<String> cycleSpeed() async {
    if (state.mode == PlaybackMode.audio) {
      final v = _settings.cycleAudioSpeed();
      await _audio.setSpeed(v);
      return 'Kecepatan ${speedLabel(v)}';
    }
    final v = _settings.cycleSpeechRate();
    return 'Kecepatan bicara ${speedLabel(v)}';
  }

  Future<void> stop() async {
    _narasiSession++;
    final item = state.item;
    if (item != null && state.mode == PlaybackMode.audio && _audio.playing) {
      _settings.saveResumePosition(item.id, _audio.position);
    }
    try {
      await _audio.stop();
    } catch (_) {}
    await _tts.stop();
    if (state.playing) state = state.copyWith(playing: false);
  }
}

final literaturPlayerProvider = NotifierProvider<LiteraturPlayer, PlayerState>(LiteraturPlayer.new);

/// "2 menit 5 detik" untuk dibacakan pembaca layar.
String spokenDuration(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  if (m == 0) return '$s detik';
  return s == 0 ? '$m menit' : '$m menit $s detik';
}

/// "02:05" untuk tampilan.
String clockDuration(Duration d) {
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
