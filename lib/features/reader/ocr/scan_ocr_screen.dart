import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/a11y/announcer.dart';
import '../../../core/services/permissions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../reader_widgets.dart';
import 'ocr_engine.dart';
import 'ocr_result.dart';

enum _CamState { starting, ready, denied, unavailable }

/// 03 / Pindai Tulisan (OCR).
class ScanOcrScreen extends ConsumerStatefulWidget {
  const ScanOcrScreen({super.key});

  @override
  ConsumerState<ScanOcrScreen> createState() => _ScanOcrScreenState();
}

class _ScanOcrScreenState extends ConsumerState<ScanOcrScreen> with WidgetsBindingObserver {
  CameraController? _camera;
  var _state = _CamState.starting;
  var _busy = false;

  Announcer get _announcer => ref.read(announcerProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WakelockPlus.enable();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start(announce: true));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    _camera?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cam = _camera;
    if (state == AppLifecycleState.inactive) {
      _camera = null;
      cam?.dispose();
      if (mounted) setState(() => _state = _CamState.starting);
    } else if (state == AppLifecycleState.resumed && cam == null) {
      _start(announce: false);
    }
  }

  Future<void> _start({required bool announce}) async {
    final perm = await requestPermission(Permission.camera);
    if (!mounted) return;
    if (perm != PermissionResult.granted) {
      setState(() => _state = _CamState.denied);
      await _announcer.haptic(HapticCue.error);
      await _announcer.say(
        'Akses kamera ditolak. Berikan izin kamera di Pengaturan agar aplikasi '
        'bisa memindai halaman buku. Tombol Buka Pengaturan ada di tengah layar.',
      );
      return;
    }
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw CameraException('none', 'Tidak ada kamera');
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: kIsWeb ? null : ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (!kIsWeb) {
        try {
          // Senter menyala otomatis saat ruangan gelap.
          await controller.setFlashMode(FlashMode.auto);
          await controller.setFocusMode(FocusMode.auto);
        } catch (_) {}
      }
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _state = _CamState.ready;
      });
      if (announce) {
        await _announcer.say(
          'Pindai Tulisan. Letakkan buku di bawah ponsel, sekitar satu jengkal. '
          'Tahan stabil, lalu ketuk bagian lime besar di bawah untuk memotret dan membacakan.',
        );
      }
    } catch (e) {
      debugPrint('Kamera gagal: $e');
      if (!mounted) return;
      setState(() => _state = _CamState.unavailable);
      await _announcer.say('Kamera tidak tersedia. Anda bisa memilih foto halaman dari galeri.');
    }
  }

  Future<void> _capture() async {
    if (_busy) return;
    final cam = _camera;
    if (cam == null || !cam.value.isInitialized) {
      await _pickFromGallery();
      return;
    }
    setState(() => _busy = true);
    await _announcer.haptic(HapticCue.tap);
    await _announcer.say('Memotret. Tahan stabil.');
    try {
      final shot = await cam.takePicture();
      await _recognize(shot);
    } catch (e) {
      debugPrint('Gagal memotret: $e');
      await _announcer.haptic(HapticCue.error);
      await _announcer.say('Gagal memotret. Coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickFromGallery() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() => _busy = true);
    try {
      await _recognize(picked);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _recognize(XFile image) async {
    await _announcer.say('Membaca tulisan, mohon tunggu.');
    try {
      final paragraphs = await ref.read(ocrEngineProvider).recognize(image);
      if (!mounted) return;
      if (paragraphs.isEmpty) {
        await _announcer.haptic(HapticCue.error);
        await _announcer.say(
          'Tidak ada tulisan terbaca. Pastikan halaman berada di depan kamera, '
          'cukup terang, dan tidak terlalu dekat. Lalu coba lagi.',
        );
        return;
      }
      await _announcer.haptic(HapticCue.success);
      if (!mounted) return;
      ref.read(ocrResultProvider.notifier).set(paragraphs);
      context.go('/ocr/hasil');
    } catch (e) {
      debugPrint('OCR gagal: $e');
      await _announcer.haptic(HapticCue.error);
      await _announcer.say('Pengenalan tulisan gagal. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: FillOrScroll(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const ScriptTitle(plain: 'Pindai', script: 'Tulisan'),
              const SizedBox(height: 12),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 260),
                  child: _buildViewfinder(),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 142,
                child: TapZone(
                  label: _busy ? 'Sedang membaca tulisan' : 'Potret dan Bacakan',
                  hint: 'Langsung membaca isi halaman buku',
                  color: AppColors.lime,
                  radius: 34,
                  onTap: _busy ? null : _capture,
                  customActions: {
                    const CustomSemanticsAction(label: 'Pilih foto dari galeri'): _pickFromGallery,
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        IconDisc(
                          size: 60,
                          child: _busy
                              ? const SizedBox.square(
                                  dimension: 26,
                                  child: CircularProgressIndicator(
                                    color: AppColors.lime,
                                    strokeWidth: 3,
                                  ),
                                )
                              : Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.lime, width: 2.5),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _busy ? 'Membaca...' : 'Potret & Bacakan',
                                style: AppText.inter(
                                  23,
                                  weight: AppText.extraBold,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Langsung membaca isi halaman buku',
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
              const SizedBox(height: 18),
              const BackHomeButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewfinder() {
    switch (_state) {
      case _CamState.denied:
        return Center(
          child: StatusCard(
            tag: 'GALAT IZIN KAMERA',
            tagColor: AppColors.danger,
            tagTextColor: AppColors.paper,
            color: AppColors.orchid,
            title: 'Akses Kamera Ditolak',
            body: 'Berikan izin kamera di Pengaturan agar aplikasi bisa memindai halaman buku.',
            actionLabel: 'Buka Pengaturan Perangkat',
            actionTextColor: AppColors.lime,
            onAction: openDeviceSettings,
          ),
        );
      case _CamState.unavailable:
        return Center(
          child: StatusCard(
            tag: 'KAMERA TIDAK TERSEDIA',
            tagColor: AppColors.ink,
            tagTextColor: AppColors.lime,
            color: AppColors.paper,
            bodyColor: AppColors.textMuted2,
            title: 'Pilih Foto Halaman',
            body: 'Kamera tidak dapat dibuka. Pilih foto halaman buku dari galeri.',
            actionLabel: 'Pilih dari Galeri',
            onAction: _pickFromGallery,
          ),
        );
      case _CamState.starting:
      case _CamState.ready:
        final cam = _camera;
        return Semantics(
          label: _state == _CamState.ready ? 'Kamera aktif' : 'Menyalakan kamera',
          excludeSemantics: true,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.viewfinder,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.lime, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (cam != null && cam.value.isInitialized)
                  FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: cam.value.previewSize?.height ?? 300,
                      height: cam.value.previewSize?.width ?? 400,
                      child: CameraPreview(cam),
                    ),
                  )
                else
                  const Center(child: CircularProgressIndicator(color: AppColors.lime)),
                const Positioned(left: 28, top: 32, child: _Corner()),
                const Positioned(right: 28, top: 32, child: _Corner()),
                const _ScanLaser(),
                Positioned(
                  left: 26,
                  right: 26,
                  bottom: 22,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(color: AppColors.lime, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.lime,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            kIsWeb
                                ? 'Kamera web · Tahan stabil'
                                : 'Kamera & senter otomatis · Tahan stabil',
                            style: AppText.inter(
                              12.5,
                              weight: AppText.bold,
                              color: AppColors.paper,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
    }
  }
}

class _Corner extends StatelessWidget {
  const _Corner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(border: Border.all(color: AppColors.lime, width: 3)),
    );
  }
}

/// Garis pindai orchid yang bergerak naik-turun (dimatikan jika pengguna
/// memilih "kurangi animasi" di sistem).
class _ScanLaser extends StatefulWidget {
  const _ScanLaser();

  @override
  State<_ScanLaser> createState() => _ScanLaserState();
}

class _ScanLaserState extends State<_ScanLaser> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Align(
        alignment: Alignment(0, -0.6 + 1.0 * _c.value),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 38),
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.orchid,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}
