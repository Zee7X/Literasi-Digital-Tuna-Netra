import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/a11y/announcer.dart';
import '../../../core/services/settings.dart';
import '../../../core/services/voice_command.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/models/literatur.dart';
import '../../../data/providers.dart';
import '../reader_widgets.dart';
import '../voice_actions.dart';
import 'literatur_player.dart';

/// 02 / Literatur Audio: satu buku per layar, navigasi dengan tombol raksasa.
class LiteraturScreen extends ConsumerStatefulWidget {
  const LiteraturScreen({super.key, this.initialId, this.autoplay = false});

  final String? initialId;
  final bool autoplay;

  @override
  ConsumerState<LiteraturScreen> createState() => _LiteraturScreenState();
}

class _LiteraturScreenState extends ConsumerState<LiteraturScreen> {
  int? _index;
  bool _introduced = false;

  Announcer get _announcer => ref.read(announcerProvider);
  LiteraturPlayer get _player => ref.read(literaturPlayerProvider.notifier);

  void _ensureIndex(List<Literatur> items) {
    if (_index != null || items.isEmpty) return;
    var i = -1;
    if (widget.initialId != null) {
      i = items.indexWhere((l) => l.id == widget.initialId);
    }
    if (i < 0) {
      i = ref.read(settingsProvider.notifier).lastLiteraturIndex.clamp(0, items.length - 1);
    }
    _index = i;
    final autoplay = widget.autoplay || widget.initialId != null;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _introduce(items, announce: true, autoplay: autoplay);
    });
  }

  Future<void> _introduce(
    List<Literatur> items, {
    required bool announce,
    bool autoplay = false,
  }) async {
    final i = _index!;
    final item = items[i];
    ref.read(settingsProvider.notifier).lastLiteraturIndex = i;
    await _player.load(item, autoplay: false);
    if (announce) {
      final prefix = _introduced ? '' : 'Literatur Audio. ';
      _introduced = true;
      final action = autoplay
          ? 'Memutar sekarang.'
          : 'Ketuk bagian ungu untuk memutar. Tombol sebelumnya dan berikutnya ada di tengah layar.';
      await _announcer.say(
        '${prefix}Buku ${i + 1} dari ${items.length}. ${item.judul}, '
        'dibacakan oleh ${item.narator}. $action',
      );
    }
    if (autoplay && mounted) await _player.toggle();
  }

  Future<void> _go(List<Literatur> items, int delta) async {
    if (items.isEmpty) return;
    final next = _index! + delta;
    if (next < 0 || next >= items.length) {
      await _announcer.haptic(HapticCue.error);
      await _announcer.say(delta < 0 ? 'Ini buku pertama.' : 'Ini buku terakhir.');
      return;
    }
    final wasPlaying = ref.read(literaturPlayerProvider).playing;
    await _player.stop();
    setState(() => _index = next);
    await _announcer.haptic(HapticCue.tap);
    await _introduce(items, announce: true, autoplay: wasPlaying);
  }

  Future<void> _toggle() async {
    final s = ref.read(literaturPlayerProvider);
    if (s.playing) {
      await _player.toggle();
      await _announcer.say('Dijeda.');
    } else {
      await _announcer.stop();
      await _player.toggle();
    }
  }

  Future<void> _skip(int seconds) async {
    final label = await _player.skip(seconds);
    await _announcer.say(label);
  }

  Future<void> _speed() async {
    final label = await _player.cycleSpeed();
    await _announcer.say(label);
  }

  Future<void> _summary(Literatur item) async {
    await _player.stop();
    await _announcer.say('Ringkasan ${item.judul}. ${item.ringkasan}');
  }

  Future<void> _onPlayerCommand(List<Literatur> items, VoiceCommand c) async {
    switch (c) {
      case VoiceCommand.putar:
        await _toggle();
      case VoiceCommand.berikutnya:
        await _go(items, 1);
      case VoiceCommand.sebelumnya:
        await _go(items, -1);
      case VoiceCommand.maju:
        await _skip(15);
      case VoiceCommand.mundur:
        await _skip(-15);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(literaturListProvider);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _player.stop();
      },
      child: Scaffold(
        backgroundColor: AppColors.paper,
        body: SafeArea(
          child: FillOrScroll(
            child: async.when(
              loading: () => const _ListLoading(),
              error: (e, _) => _ListMessage(
                card: StatusCard(
                  tag: 'GAGAL MEMUAT',
                  tagColor: AppColors.danger,
                  tagTextColor: AppColors.paper,
                  color: AppColors.orchid,
                  title: 'Katalog Tidak Dapat Dimuat',
                  body: '$e',
                  actionLabel: 'Coba Lagi',
                  actionTextColor: AppColors.lime,
                  onAction: () => ref.invalidate(literaturListProvider),
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return _ListMessage(
                    card: StatusCard(
                      tag: 'KATALOG KOSONG',
                      tagColor: AppColors.orchid,
                      tagTextColor: AppColors.ink,
                      color: AppColors.zinc100,
                      bodyColor: AppColors.textMuted2,
                      title: 'Belum Ada Buku Suara',
                      body: 'Daftar buku masih kosong. Muat ulang daftar terbaru sekarang.',
                      actionLabel: 'Muat Ulang Katalog',
                      onAction: () => ref.invalidate(literaturListProvider),
                    ),
                  );
                }
                _ensureIndex(items);
                final i = (_index ?? 0).clamp(0, items.length - 1);
                return _Player(
                  items: items,
                  index: i,
                  onPrev: () => _go(items, -1),
                  onNext: () => _go(items, 1),
                  onToggle: _toggle,
                  onSkip: _skip,
                  onSpeed: _speed,
                  onSummary: () => _summary(items[i]),
                  onVoice: () => listenVoiceCommand(
                    context,
                    ref,
                    onPlayerCommand: (c) => _onPlayerCommand(items, c),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Player extends ConsumerWidget {
  const _Player({
    required this.items,
    required this.index,
    required this.onPrev,
    required this.onNext,
    required this.onToggle,
    required this.onSkip,
    required this.onSpeed,
    required this.onSummary,
    required this.onVoice,
  });

  final List<Literatur> items;
  final int index;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onToggle;
  final void Function(int seconds) onSkip;
  final VoidCallback onSpeed;
  final VoidCallback onSummary;
  final VoidCallback onVoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = items[index];
    final player = ref.watch(literaturPlayerProvider);
    final isCurrent = player.item?.id == item.id;
    final playing = isCurrent && player.playing;

    String status;
    String? spoken;
    if (isCurrent && player.loading) {
      final p = player.downloadProgress;
      status = p == null ? 'Memuat audio...' : 'Mengunduh audio ${(p * 100).round()}%';
      spoken = status;
    } else if (isCurrent && player.mode == PlaybackMode.narasi) {
      final para = 'Paragraf ${player.paragraph + 1} dari ${player.paragraphCount}';
      status = playing ? 'Sedang dibacakan · $para' : 'Narasi suara perangkat · $para';
      spoken = status;
    } else if (isCurrent && player.duration != null) {
      final pos = player.position;
      final dur = player.duration!;
      status = '${playing ? 'Diputar' : 'Dijeda'} · ${clockDuration(pos)} / ${clockDuration(dur)}';
      spoken = '${spokenDuration(pos)} dari ${spokenDuration(dur)}';
    } else {
      status = 'Ketuk untuk putar atau hentikan suara buku';
    }

    final actions = <CustomSemanticsAction, VoidCallback>{
      const CustomSemanticsAction(label: 'Maju 15 detik atau paragraf berikutnya'): () =>
          onSkip(15),
      const CustomSemanticsAction(label: 'Mundur 15 detik atau paragraf sebelumnya'): () =>
          onSkip(-15),
      const CustomSemanticsAction(label: 'Ganti kecepatan'): onSpeed,
      const CustomSemanticsAction(label: 'Dengar ringkasan'): onSummary,
      const CustomSemanticsAction(label: 'Perintah suara'): onVoice,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            item.judul,
            style: AppText.inter(22, weight: AppText.extraBold, letterSpacing: -0.5),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Literatur Audio · Buku ${index + 1} dari ${items.length}',
          style: AppText.inter(13.5, weight: AppText.semiBold, color: AppColors.textMuted),
        ),
        const SizedBox(height: 12),
        _HeroBookCard(item: item),
        const SizedBox(height: 18),
        SizedBox(
          height: 110,
          child: Row(
            children: [
              Expanded(
                child: TapZone(
                  label: 'Buku sebelumnya',
                  hint: index == 0 ? 'Ini buku pertama' : items[index - 1].judul,
                  color: AppColors.zinc100,
                  radius: 24,
                  border: const BorderSide(color: AppColors.ink, width: 2),
                  onTap: onPrev,
                  child: Center(
                    child: Text(
                      '< Sebelumnya',
                      textAlign: TextAlign.center,
                      style: AppText.inter(16, weight: AppText.extraBold),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TapZone(
                  label: 'Buku berikutnya',
                  hint: index == items.length - 1 ? 'Ini buku terakhir' : items[index + 1].judul,
                  color: AppColors.zinc100,
                  radius: 24,
                  border: const BorderSide(color: AppColors.ink, width: 2),
                  onTap: onNext,
                  child: Center(
                    child: Text(
                      'Berikutnya >',
                      textAlign: TextAlign.center,
                      style: AppText.inter(16, weight: AppText.extraBold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 200),
            child: TapZone(
              label: playing ? 'Jeda audio' : 'Putar audio',
              value: spoken,
              hint: 'Tekan lama untuk perintah suara',
              color: AppColors.orchid,
              onTap: onToggle,
              onLongPress: onVoice,
              customActions: actions,
              child: Stack(
                children: [
                  const Positioned(
                    right: -8,
                    bottom: 0,
                    top: 10,
                    width: 170,
                    child: Illustration('cat_headphones'),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 150, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Icon(
                              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              size: 34,
                              color: AppColors.ink,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'PUTAR /\nJEDA\nAUDIO',
                          style: AppText.inter(
                            28,
                            weight: AppText.black,
                            letterSpacing: -0.8,
                            height: 30,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          status,
                          style: AppText.inter(14, weight: AppText.semiBold, height: 19),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const BackHomeButton(style: BackStyle.carbon),
      ],
    );
  }
}

class _HeroBookCard extends StatelessWidget {
  const _HeroBookCard({required this.item});
  final Literatur item;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${item.babLabel}. ${item.kategori.label}. ${item.ringkasan}',
      excludeSemantics: true,
      child: SizedBox(
        height: 200,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 8,
              right: 4,
              top: 18,
              bottom: 4,
              child: Transform.rotate(
                angle: 0.035,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              width: 40,
                              height: 30,
                              child: NetImage(url: item.coverUrl, fallback: const _AudioChip()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'LIDITUNE',
                                style: AppText.inter(
                                  34,
                                  weight: AppText.black,
                                  letterSpacing: -1.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              'SUARA KAMU\nBAHASA INDONESIA',
                              style: AppText.inter(10, weight: AppText.bold, height: 13),
                            ),
                          ),
                          Text(item.babLabel, style: AppText.inter(14, weight: AppText.extraBold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              child: Sticker(
                angle: 0.14,
                child: Text(
                  'BUKU SUARA\nUNTUK\nSEMUA ORANG',
                  style: AppText.inter(11, weight: AppText.extraBold, height: 13),
                ),
              ),
            ),
            const Positioned(right: 14, top: -6, child: _Smiley()),
          ],
        ),
      ),
    );
  }
}

class _AudioChip extends StatelessWidget {
  const _AudioChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.zinc200,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.ink),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(height: 1.2, color: AppColors.ink),
          Container(height: 1.2, color: AppColors.ink),
        ],
      ),
    );
  }
}

class _Smiley extends StatelessWidget {
  const _Smiley();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: -0.08,
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.zinc100,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ink, width: 2),
          ),
          child: CustomPaint(painter: _SmilePainter()),
        ),
      ),
    );
  }
}

class _SmilePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = AppColors.ink;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(18, 16, 4, 8), const Radius.circular(2)),
      fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(28, 16, 4, 8), const Radius.circular(2)),
      fill,
    );
    final stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(14, 31)
      ..quadraticBezierTo(25, 43, 36, 31);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ListLoading extends StatelessWidget {
  const _ListLoading();

  @override
  Widget build(BuildContext context) {
    return const _ListMessage(
      card: StatusCard(
        tag: 'MEMUAT KATALOG',
        title: 'Menyiapkan Literatur Suara',
        body: 'Mengambil daftar buku suara terbaru. Mohon tunggu sebentar.',
        progress: null,
      ),
    );
  }
}

class _ListMessage extends StatelessWidget {
  const _ListMessage({required this.card});
  final Widget card;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Semantics(
          header: true,
          child: Text(
            'Literatur Audio',
            style: AppText.inter(22, weight: AppText.extraBold, letterSpacing: -0.5),
          ),
        ),
        const SizedBox(height: 20),
        card,
        const Spacer(),
        const SizedBox(height: 20),
        const BackHomeButton(style: BackStyle.carbon),
      ],
    );
  }
}
