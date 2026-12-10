import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/a11y/announcer.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../reader_widgets.dart';
import 'ocr_result.dart';

/// 04 / Hasil Bacakan (Teks & TTS). Teks langsung dibacakan otomatis.
class OcrResultScreen extends ConsumerStatefulWidget {
  const OcrResultScreen({super.key});

  @override
  ConsumerState<OcrResultScreen> createState() => _OcrResultScreenState();
}

class _OcrResultScreenState extends ConsumerState<OcrResultScreen> {
  int _paragraph = 0;
  bool _reading = false;
  int _session = 0;
  final _scroll = ScrollController();
  final _keys = <int, GlobalKey>{};

  // Disimpan di initState: `ref` tidak boleh dipakai di dispose().
  late final TtsService _tts = ref.read(ttsProvider);
  Announcer get _announcer => ref.read(announcerProvider);
  List<String> get _paragraphs => ref.read(ocrResultProvider);

  @override
  void initState() {
    super.initState();
    _tts; // inisialisasi sebelum widget bisa di-dispose
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (_paragraphs.isEmpty) {
        context.go('/ocr');
        return;
      }
      final words = wordCount(_paragraphs);
      await _announcer.say('Hasil bacakan. $words kata terbaca. Mulai membacakan.');
      if (mounted) unawaited(_readFrom(0));
    });
  }

  @override
  void dispose() {
    _session++;
    _tts.stop();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _readFrom(int start) async {
    final session = ++_session;
    final paragraphs = _paragraphs;
    setState(() {
      _paragraph = start.clamp(0, paragraphs.length - 1);
      _reading = true;
    });
    while (mounted && session == _session && _paragraph < paragraphs.length) {
      _scrollToActive();
      final ok = await _tts.speak(paragraphs[_paragraph]);
      if (!mounted || session != _session) return;
      if (!ok) break;
      if (_paragraph + 1 >= paragraphs.length) {
        setState(() => _reading = false);
        await _announcer.say(
          'Selesai. Ketuk bagian hitam untuk membacakan ulang, '
          'atau kembali ke beranda untuk memindai halaman berikutnya.',
        );
        return;
      }
      setState(() => _paragraph++);
    }
    if (mounted && session == _session) setState(() => _reading = false);
  }

  Future<void> _stop() async {
    _session++;
    await _tts.stop();
    if (mounted) setState(() => _reading = false);
  }

  Future<void> _toggle() async {
    if (_reading) {
      await _stop();
      await _announcer.say('Dijeda.');
    } else {
      // Jika sudah di paragraf terakhir dan selesai, ulang dari awal.
      await _readFrom(_paragraph >= _paragraphs.length - 1 && !_reading ? 0 : _paragraph);
    }
  }

  Future<void> _move(int delta) async {
    final next = _paragraph + delta;
    if (next < 0 || next >= _paragraphs.length) {
      await _announcer.haptic(HapticCue.error);
      await _announcer.say(delta < 0 ? 'Ini paragraf pertama.' : 'Ini paragraf terakhir.');
      return;
    }
    await _readFrom(next);
  }

  Future<void> _copy() async {
    await _stop();
    await Clipboard.setData(ClipboardData(text: _paragraphs.join('\n\n')));
    await _announcer.haptic(HapticCue.success);
    await _announcer.say('Teks disalin.');
  }

  Future<void> _share() async {
    await _stop();
    await SharePlus.instance.share(ShareParams(text: _paragraphs.join('\n\n')));
  }

  void _scrollToActive() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _keys[_paragraph]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          alignment: 0.1,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final paragraphs = ref.watch(ocrResultProvider);
    final words = wordCount(paragraphs);
    final actions = <CustomSemanticsAction, VoidCallback>{
      const CustomSemanticsAction(label: 'Paragraf berikutnya'): () => _move(1),
      const CustomSemanticsAction(label: 'Paragraf sebelumnya'): () => _move(-1),
      const CustomSemanticsAction(label: 'Salin teks'): _copy,
      const CustomSemanticsAction(label: 'Bagikan teks'): _share,
      const CustomSemanticsAction(label: 'Pindai halaman berikutnya'): () => context.go('/ocr'),
    };
    return Scaffold(
      backgroundColor: AppColors.paper,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              Semantics(
                header: true,
                child: Text(
                  'Hasil Bacakan',
                  style: AppText.inter(23, weight: AppText.extraBold, letterSpacing: -0.5),
                ),
              ),
              const SizedBox(height: 12),
              _VoiceStrip(reading: _reading),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.readingCard,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.ink, width: 2),
                  ),
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'TEKS HASIL PINDAI · $words KATA',
                        style: AppText.inter(
                          11.5,
                          weight: AppText.bold,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: Scrollbar(
                          controller: _scroll,
                          child: ListView.separated(
                            controller: _scroll,
                            itemCount: paragraphs.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 12),
                            itemBuilder: (context, i) => _ParagraphView(
                              key: _keys.putIfAbsent(i, GlobalKey.new),
                              text: paragraphs[i],
                              active: i == _paragraph,
                              onTap: () => _readFrom(i),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Paragraf ${_paragraph + 1} dari ${paragraphs.length} · $words Kata Terbaca',
                        style: AppText.inter(
                          12.5,
                          weight: AppText.semiBold,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 120,
                child: TapZone(
                  label: _reading ? 'Jeda bacaan' : 'Bacakan ulang',
                  value: 'Paragraf ${_paragraph + 1} dari ${paragraphs.length}',
                  hint: 'Gunakan tindakan lainnya untuk pindah paragraf, salin, atau bagikan',
                  color: AppColors.ink,
                  radius: 34,
                  onTap: _toggle,
                  customActions: actions,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Bacakan Ulang / Jeda',
                            textAlign: TextAlign.center,
                            style: AppText.inter(
                              22,
                              weight: AppText.extraBold,
                              color: AppColors.lime,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ketuk area ini untuk mengulang suara teks',
                            textAlign: TextAlign.center,
                            style: AppText.inter(
                              13.5,
                              weight: AppText.medium,
                              color: AppColors.zinc200,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              BackHomeButton(style: BackStyle.light, onBeforeLeave: _stop),
            ],
          ),
        ),
      ),
    );
  }
}

class _VoiceStrip extends StatelessWidget {
  const _VoiceStrip({required this.reading});
  final bool reading;

  @override
  Widget build(BuildContext context) {
    Widget bar(double h) => Container(
      width: 4,
      height: h,
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(2)),
    );
    return Semantics(
      liveRegion: true,
      label: reading ? 'Sedang membacakan' : 'Bacaan dijeda',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.orchid,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.ink, width: 1.5),
        ),
        child: Row(
          children: [
            bar(18),
            const SizedBox(width: 3),
            bar(28),
            const SizedBox(width: 3),
            bar(14),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reading ? 'Sedang Membacakan' : 'Bacaan Dijeda',
                    style: AppText.inter(15, weight: AppText.extraBold),
                  ),
                  Text(
                    'Suara Indonesia · id-ID',
                    style: AppText.inter(12, weight: AppText.semiBold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParagraphView extends ConsumerWidget {
  const _ParagraphView({super.key, required this.text, required this.active, required this.onTap});

  final String text;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final base = AppText.inter(
      active ? 19 : 18,
      weight: active ? AppText.bold : AppText.medium,
      height: active ? 27 : 26,
    );
    Widget content = Text(text, style: base);
    if (active) {
      // Sorot kata yang sedang diucapkan untuk pengguna low vision.
      content = ValueListenableBuilder<SpokenRange?>(
        valueListenable: ref.watch(ttsProvider).range,
        builder: (context, range, _) {
          if (range == null || range.end > text.length || range.start >= range.end) {
            return Text(text, style: base);
          }
          return Text.rich(
            TextSpan(
              style: base,
              children: [
                TextSpan(text: text.substring(0, range.start)),
                TextSpan(
                  text: text.substring(range.start, range.end),
                  style: const TextStyle(backgroundColor: AppColors.ink, color: AppColors.lime),
                ),
                TextSpan(text: text.substring(range.end)),
              ],
            ),
          );
        },
      );
    }
    return Semantics(
      button: true,
      label: text,
      hint: 'Ketuk untuk membacakan dari paragraf ini',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: active
              ? const EdgeInsets.fromLTRB(14, 12, 14, 12)
              : const EdgeInsets.symmetric(horizontal: 2),
          decoration: active
              ? BoxDecoration(
                  color: AppColors.lime,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.ink, width: 1.5),
                )
              : null,
          child: content,
        ),
      ),
    );
  }
}
