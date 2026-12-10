import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/a11y/announcer.dart';
import '../../../core/services/permissions.dart';
import '../../../core/services/settings.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/services/voice_command.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/providers.dart';
import '../literatur/literatur_player.dart';
import '../reader_widgets.dart';

final _cameraPermissionProvider = FutureProvider.autoDispose<PermissionResult>(
  (ref) => checkPermission(Permission.camera),
);

/// 05 / Status & Bantuan Suara: kondisi katalog, suara, dan izin kamera.
class StatusScreen extends ConsumerStatefulWidget {
  const StatusScreen({super.key});

  @override
  ConsumerState<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends ConsumerState<StatusScreen>
    with AnnounceOnOpen, WidgetsBindingObserver {
  @override
  String get openingAnnouncement =>
      'Status Pembaca. Berisi kondisi katalog buku, pengaturan suara, dan izin kamera.';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Kembali dari Pengaturan perangkat: perbarui status izin.
    if (state == AppLifecycleState.resumed) ref.invalidate(_cameraPermissionProvider);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(literaturListProvider);
    final player = ref.watch(literaturPlayerProvider);
    final settings = ref.watch(settingsProvider);
    final camera = ref.watch(_cameraPermissionProvider);
    final announcer = ref.read(announcerProvider);
    final ttsIndonesian = ref.read(ttsProvider).indonesianAvailable;

    final Widget catalogCard;
    if (player.loading && player.item != null) {
      final p = player.downloadProgress;
      catalogCard = StatusCard(
        tag: 'MEMUAT AUDIO',
        title: 'Menyiapkan Literatur Suara',
        body:
            'Mengunduh berkas audio ${player.item!.babLabel}. Suara akan otomatis diputar setelah selesai.',
        progress: p ?? 0,
        progressLabel: p == null ? 'Menyiapkan...' : '${(p * 100).round()}% selesai',
      );
    } else {
      catalogCard = catalog.when(
        loading: () => const StatusCard(
          tag: 'MEMUAT KATALOG',
          title: 'Menyiapkan Literatur Suara',
          body: 'Mengambil daftar buku suara terbaru.',
          progress: 0.3,
        ),
        error: (e, _) => StatusCard(
          tag: 'GAGAL MEMUAT',
          tagColor: AppColors.danger,
          tagTextColor: AppColors.paper,
          title: 'Katalog Tidak Dapat Dimuat',
          body: '$e',
          actionLabel: 'Coba Lagi',
          actionTextColor: AppColors.lime,
          onAction: () => ref.invalidate(literaturListProvider),
        ),
        data: (items) => items.isEmpty
            ? StatusCard(
                tag: 'KATALOG KOSONG',
                tagColor: AppColors.orchid,
                tagTextColor: AppColors.ink,
                color: AppColors.paper,
                bodyColor: AppColors.textMuted2,
                title: 'Belum Ada Buku Suara',
                body: 'Daftar buku untuk kategori ini masih kosong. Muat ulang daftar terbaru sekarang.',
                actionLabel: 'Muat Ulang Katalog',
                onAction: () => ref.invalidate(literaturListProvider),
              )
            : StatusCard(
                tag: 'KATALOG SIAP',
                title: '${items.length} Buku Suara Tersedia',
                body: 'Buka Literatur Audio dari beranda, atau pindai kode QR pada sampul buku.',
                progress: 1,
                progressLabel: 'Semua daftar terbaru sudah dimuat',
              ),
      );
    }

    final voiceCard = StatusCard(
      tag: 'SUARA PEMBACA',
      tagColor: AppColors.orchid,
      tagTextColor: AppColors.ink,
      color: AppColors.paper,
      bodyColor: AppColors.textMuted2,
      title: 'Kecepatan Bicara ${speedLabel(settings.speechRate)}',
      body: ttsIndonesian
          ? 'Suara Bahasa Indonesia aktif. Ketuk tombol untuk mengganti kecepatan bicara.'
          : 'Suara Bahasa Indonesia belum terpasang. Pasang di Pengaturan, Bahasa, Keluaran teks ke ucapan.',
      actionLabel: 'Ganti Kecepatan Bicara',
      onAction: () async {
        final v = ref.read(settingsProvider.notifier).cycleSpeechRate();
        await announcer.say('Kecepatan bicara ${speedLabel(v)}');
      },
    );

    final cameraCard = camera.when(
      loading: () => const SizedBox(height: 120),
      error: (_, _) => const SizedBox.shrink(),
      data: (status) => status == PermissionResult.granted
          ? StatusCard(
              tag: 'IZIN KAMERA AKTIF',
              color: AppColors.orchid,
              title: 'Kamera Siap Memindai',
              body: 'Tekan lama di area kosong beranda untuk memberi perintah suara.',
              actionLabel: 'Dengar Daftar Perintah Suara',
              actionTextColor: AppColors.lime,
              onAction: () => announcer.say(voiceCommandHelp),
            )
          : StatusCard(
              tag: 'GALAT IZIN KAMERA',
              tagColor: AppColors.danger,
              tagTextColor: AppColors.paper,
              color: AppColors.orchid,
              title: 'Akses Kamera Ditolak',
              body: 'Berikan izin kamera di Pengaturan agar aplikasi bisa memindai halaman buku.',
              actionLabel: 'Buka Pengaturan Perangkat',
              actionTextColor: AppColors.lime,
              onAction: status == PermissionResult.permanentlyDenied
                  ? openDeviceSettings
                  : () async {
                      await requestPermission(Permission.camera);
                      ref.invalidate(_cameraPermissionProvider);
                    },
            ),
    );

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: FillOrScroll(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 4),
              const ScriptTitle(plain: 'Status', script: 'Pembaca', size: 28),
              const SizedBox(height: 14),
              catalogCard,
              gap12,
              voiceCard,
              gap12,
              cameraCard,
              const Spacer(),
              gap12,
              const BackHomeButton(),
            ],
          ),
        ),
      ),
    );
  }
}
