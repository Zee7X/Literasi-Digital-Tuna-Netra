import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/a11y/announcer.dart';
import '../../../core/services/voice_command.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../voice_actions.dart';

/// Dibacakan sekali per peluncuran aplikasi.
bool _greeted = false;

/// 01 / Beranda Pembaca: tiga zona raksasa, tanpa bottom bar.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _hint =
      'Anda tidak menekan pilihan apa pun. Atas: Bacakan Tulisan. '
      'Tengah: Literatur Audio. Bawah: Pindai Kode QR. '
      'Tekan lama di area kosong untuk perintah suara.';

  // Pemicu Studio tersembunyi: 7 ketukan cepat pada judul dalam 3 detik.
  static const _secretTaps = 7;
  static const _secretWindow = Duration(seconds: 3);
  final _taps = <DateTime>[];
  Timer? _singleTapTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final announcer = ref.read(announcerProvider);
      if (!_greeted) {
        _greeted = true;
        announcer.say(
          'Selamat datang di Liditune. Ada tiga pilihan besar. '
          'Atas: Bacakan Tulisan. Tengah: Literatur Audio. Bawah: Pindai Kode QR. '
          'Tekan lama di area kosong untuk perintah suara.',
        );
      } else {
        announcer.say('Beranda.');
      }
    });
  }

  @override
  void dispose() {
    _singleTapTimer?.cancel();
    super.dispose();
  }

  void _onBlankTap() {
    final announcer = ref.read(announcerProvider);
    announcer.haptic(HapticCue.tap);
    announcer.say(_hint);
  }

  void _onTitleTap() {
    final now = DateTime.now();
    _taps
      ..add(now)
      ..removeWhere((t) => now.difference(t) > _secretWindow);
    _singleTapTimer?.cancel();
    if (_taps.length >= _secretTaps) {
      _taps.clear();
      // Sengaja tanpa suara dan tanpa label: hanya getar singkat.
      ref.read(announcerProvider).haptic(HapticCue.tap);
      context.go('/admin/login');
      return;
    }
    if (_taps.length == 1) {
      // Satu ketukan biasa tetap mendapat panduan, setelah dipastikan
      // bukan rangkaian ketukan.
      _singleTapTimer = Timer(const Duration(milliseconds: 700), () {
        if (mounted && _taps.length == 1) _onBlankTap();
      });
    }
  }

  Future<void> _voice() => listenVoiceCommand(context, ref);

  @override
  Widget build(BuildContext context) {
    final voiceAction = const CustomSemanticsAction(label: 'Perintah suara');
    final helpAction = const CustomSemanticsAction(label: 'Dengar bantuan perintah');
    final statusAction = const CustomSemanticsAction(label: 'Status pembaca dan pengaturan suara');
    final aboutAction = const CustomSemanticsAction(label: 'Panduan aksesibilitas');
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: _onBlankTap,
          onLongPress: _voice,
          child: FillOrScroll(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Semantics(
                  header: true,
                  label: 'Mau dengar apa hari ini?',
                  hint: 'Liditune, pembaca untuk tunanetra',
                  customSemanticsActions: {
                    voiceAction: _voice,
                    helpAction: () => ref.read(announcerProvider).say(voiceCommandHelp),
                    statusAction: () => context.go('/status'),
                    aboutAction: () => context.push('/tentang'),
                  },
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: _onTitleTap,
                    child: const _HeroTitle(),
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: _HomeCard(
                    color: AppColors.lime,
                    title: 'Bacakan Tulisan',
                    subtitle: 'Potret halaman buku & baca suara otomatis',
                    hint: 'Membuka kamera untuk membaca tulisan',
                    icon: const _ScanGlyph(),
                    art: const _CardArt.hand(),
                    onTap: () => context.go('/ocr'),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _HomeCard(
                    color: AppColors.paper,
                    title: 'Literatur Audio',
                    subtitle: 'Dengarkan daftar buku suara & bab bacaan',
                    subtitleColor: AppColors.textMuted2,
                    subtitleWeight: AppText.medium,
                    hint: 'Membuka daftar buku suara',
                    icon: const _HeadphoneGlyph(),
                    art: const _CardArt.book(),
                    onTap: () => context.go('/literatur'),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _HomeCard(
                    color: AppColors.orchid,
                    title: 'Pindai Kode QR',
                    subtitle: 'Pindai QR sampul buku secara instan',
                    hint: 'Membuka kamera untuk memindai kode QR pada sampul buku',
                    icon: const _QrGlyph(),
                    art: const _CardArt.qr(),
                    onTap: () => context.go('/qr'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroTitle extends StatelessWidget {
  const _HeroTitle();

  @override
  Widget build(BuildContext context) {
    final style = AppText.inter(
      32,
      weight: AppText.extraBold,
      color: AppColors.paper,
      letterSpacing: -1.5,
      height: 36,
    );
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Mau dengar', style: style),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 10,
            children: [
              Text('apa', style: style),
              Transform.rotate(angle: -0.06, child: Text('hari ini?', style: AppText.script(33))),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.color,
    required this.title,
    required this.subtitle,
    required this.hint,
    required this.icon,
    required this.art,
    required this.onTap,
    this.subtitleColor = AppColors.ink,
    this.subtitleWeight = AppText.semiBold,
  });

  final Color color;
  final String title;
  final String subtitle;
  final String hint;
  final Widget icon;
  final _CardArt art;
  final VoidCallback onTap;
  final Color subtitleColor;
  final FontWeight subtitleWeight;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 150),
      child: TapZone(
        label: title,
        hint: '$subtitle. $hint',
        color: color,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, c) {
            final artWidth = (c.maxWidth * 0.33).clamp(90.0, 140.0);
            return Stack(
              children: [
                art.build(artWidth),
                Padding(
                  // Ilustrasi tidak boleh menutupi teks (lihat desain: teks berakhir
                  // tepat sebelum ilustrasi).
                  padding: EdgeInsets.fromLTRB(18, 16, artWidth + 16, 16),
                  child: Row(
                    children: [
                      IconDisc(child: icon),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: AppText.inter(
                                18,
                                weight: AppText.extraBold,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              style: AppText.inter(
                                14,
                                weight: subtitleWeight,
                                color: subtitleColor,
                                height: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Ilustrasi kanan pada kartu beranda.
class _CardArt {
  const _CardArt.hand() : _kind = 0;
  const _CardArt.book() : _kind = 1;
  const _CardArt.qr() : _kind = 2;
  final int _kind;

  Widget build(double width) {
    switch (_kind) {
      case 0:
        return Positioned.fill(
          child: Stack(
            children: [
              Positioned(
                top: 0,
                right: 4,
                width: width + 12,
                child: const Illustration('hand_phone'),
              ),
              Positioned(
                right: 24,
                bottom: 18,
                child: Sticker(
                  angle: 0.1,
                  color: AppColors.lime,
                  radius: 14,
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 2),
                  child: Text('Pindai!', style: AppText.script(12, color: AppColors.ink)),
                ),
              ),
            ],
          ),
        );
      case 1:
        return Positioned(
          right: 12,
          top: 0,
          bottom: 0,
          width: width + 8,
          child: const Center(child: Illustration('headphones_book')),
        );
      default:
        return Positioned(
          right: 14,
          top: 0,
          bottom: 0,
          width: width,
          child: const Center(child: Illustration('qr_halftone')),
        );
    }
  }
}

class _ScanGlyph extends StatelessWidget {
  const _ScanGlyph();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 30,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.paper, width: 2),
            ),
          ),
          Container(width: 28, height: 2.5, color: AppColors.lime),
        ],
      ),
    );
  }
}

class _HeadphoneGlyph extends StatelessWidget {
  const _HeadphoneGlyph();

  @override
  Widget build(BuildContext context) {
    Widget cup() => Container(
      width: 6,
      height: 12,
      decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(3)),
    );
    return SizedBox(
      width: 32,
      height: 26,
      child: Stack(
        children: [
          Positioned(
            left: 4,
            right: 4,
            top: 0,
            height: 18,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.paper, width: 2.5),
              ),
            ),
          ),
          Positioned(left: 0, bottom: 0, child: cup()),
          Positioned(right: 0, bottom: 0, child: cup()),
        ],
      ),
    );
  }
}

class _QrGlyph extends StatelessWidget {
  const _QrGlyph();

  @override
  Widget build(BuildContext context) {
    Widget sq({bool filled = false}) => Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: filled ? AppColors.lime : null,
        borderRadius: BorderRadius.circular(2),
        border: filled ? null : Border.all(color: AppColors.paper, width: 2),
      ),
    );
    return SizedBox.square(
      dimension: 26,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [sq(), sq()]),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [sq(), sq(filled: true)],
          ),
        ],
      ),
    );
  }
}
