import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/a11y/announcer.dart';
import '../../../core/router/qr_payload.dart';
import '../../../core/services/permissions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../ocr/ocr_result.dart';
import '../reader_widgets.dart';

/// Pindai Kode QR pada sampul buku.
class ScanQrScreen extends ConsumerStatefulWidget {
  const ScanQrScreen({super.key});

  @override
  ConsumerState<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends ConsumerState<ScanQrScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
    autoStart: false,
  );
  bool _handled = false;
  bool _denied = false;
  bool _torch = false;

  Announcer get _announcer => ref.read(announcerProvider);

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final perm = await requestPermission(Permission.camera);
    if (!mounted) return;
    if (perm != PermissionResult.granted) {
      setState(() => _denied = true);
      await _announcer.haptic(HapticCue.error);
      await _announcer.say(
        'Akses kamera ditolak. Berikan izin kamera di Pengaturan. '
        'Tombol Buka Pengaturan ada di tengah layar.',
      );
      return;
    }
    try {
      await _controller.start();
    } catch (_) {}
    await _announcer.say(
      'Pindai Kode QR. Arahkan kamera ke sampul buku, pelan-pelan dari jarak '
      'sekitar dua jengkal. Ponsel akan bergetar saat kode ditemukan.',
    );
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handled) return;
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere((v) => v != null && v.trim().isNotEmpty, orElse: () => null);
    if (raw == null) return;
    _handled = true;
    await _controller.stop();
    await _announcer.haptic(HapticCue.success);
    if (!mounted) return;
    switch (QrPayload.parse(raw)) {
      case QrLiteratur(:final id):
        await _announcer.say('Kode QR buku ditemukan. Membuka literatur.');
        if (mounted) context.go('/literatur?id=${Uri.encodeComponent(id)}');
      case QrAdmin():
        // Pintu Studio: tidak diumumkan ke pembaca.
        context.go('/admin/login');
      case QrHome():
        context.go('/');
      case QrText(:final text):
        await _announcer.say('Kode QR berisi teks. Membacakan isinya.');
        ref.read(ocrResultProvider.notifier).set([text]);
        if (mounted) context.go('/ocr/hasil');
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
      setState(() => _torch = !_torch);
      await _announcer.say(_torch ? 'Senter menyala.' : 'Senter mati.');
    } catch (_) {
      await _announcer.say('Senter tidak tersedia.');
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
              const ScriptTitle(plain: 'Pindai', script: 'Kode QR', scriptColor: AppColors.orchid),
              const SizedBox(height: 12),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 260),
                  child: _denied
                      ? Center(
                          child: StatusCard(
                            tag: 'GALAT IZIN KAMERA',
                            tagColor: AppColors.danger,
                            tagTextColor: AppColors.paper,
                            color: AppColors.orchid,
                            title: 'Akses Kamera Ditolak',
                            body: 'Berikan izin kamera di Pengaturan agar aplikasi bisa memindai kode QR.',
                            actionLabel: 'Buka Pengaturan Perangkat',
                            actionTextColor: AppColors.lime,
                            onAction: openDeviceSettings,
                          ),
                        )
                      : Semantics(
                          label: 'Kamera pemindai QR aktif',
                          excludeSemantics: true,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.viewfinder,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: AppColors.orchid, width: 2),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                MobileScanner(
                                  controller: _controller,
                                  onDetect: _onDetect,
                                  errorBuilder: (context, error) => Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Text(
                                        'Kamera tidak dapat dibuka.',
                                        textAlign: TextAlign.center,
                                        style: AppText.inter(16, color: AppColors.paper),
                                      ),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Container(
                                    width: 200,
                                    height: 200,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(color: AppColors.lime, width: 3),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 142,
                child: TapZone(
                  label: _torch ? 'Matikan senter' : 'Nyalakan senter',
                  hint: 'Arahkan kamera ke kode QR pada sampul buku. Ponsel bergetar saat kode ditemukan',
                  color: AppColors.orchid,
                  radius: 34,
                  onTap: _toggleTorch,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        IconDisc(
                          size: 60,
                          child: Icon(
                            _torch ? Icons.flashlight_off_rounded : Icons.flashlight_on_rounded,
                            color: AppColors.lime,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Arahkan ke Sampul',
                                style: AppText.inter(
                                  22,
                                  weight: AppText.extraBold,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _torch
                                    ? 'Senter menyala · ketuk untuk mematikan'
                                    : 'Ketuk untuk menyalakan senter',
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
}
