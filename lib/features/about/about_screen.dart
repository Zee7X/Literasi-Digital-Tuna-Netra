import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/config/env.dart';
import '../../core/services/voice_command.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/neo_widgets.dart';
import '../admin/admin_widgets.dart';

final _versionProvider = FutureProvider<String>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  } catch (_) {
    return '-';
  }
});

/// Tentang Liditune & Panduan Aksesibilitas.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(_versionProvider).value ?? '';
    return AdminScaffold(
      children: [
        AdminTitleBar(
          plain: 'Tentang',
          script: 'Liditune',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        gap16,
        const _Section(
          color: AppColors.lime,
          tag: 'LITERASI DIGITAL',
          title: 'Aplikasi Khusus Tunanetra & Low Vision',
          body:
              'Liditune membantu pembaca tunanetra membaca tulisan di buku lewat kamera, '
              'mendengarkan literatur audio, dan membuka buku dengan memindai kode QR pada sampul. '
              'Pengelola mengatur katalog melalui Studio yang terpisah dari layar pembaca.',
        ),
        gap12,
        const _Section(
          color: AppColors.paper,
          tag: 'CARA PAKAI BERANDA',
          title: 'Tiga Zona Raksasa',
          body:
              'Atas: Bacakan Tulisan. Tengah: Literatur Audio. Bawah: Pindai Kode QR. '
              'Setiap layar memiliki tombol Kembali ke Beranda di bagian paling bawah. '
              'Ketuk area kosong untuk mendengar panduan, dan tekan lama area kosong untuk perintah suara.',
        ),
        gap12,
        const _Section(
          color: AppColors.orchid,
          tag: 'PERINTAH SUARA',
          title: 'Bicara ke Liditune',
          body: voiceCommandHelp,
        ),
        gap12,
        const _Section(
          color: AppColors.surfaceDark,
          tag: 'PEMBACA LAYAR',
          tagColor: AppColors.lime,
          tagText: AppColors.ink,
          title: 'TalkBack & VoiceOver',
          titleColor: AppColors.paper,
          bodyColor: AppColors.zinc300,
          body:
              'Semua tombol memiliki label suara. Saat pembaca layar aktif, Liditune tidak '
              'memakai suaranya sendiri untuk panduan agar tidak bertabrakan. Di pemutar dan '
              'hasil bacakan, buka menu tindakan (TalkBack: geser ke atas lalu ke kanan, atau '
              'ketuk tiga jari; VoiceOver: geser ke atas atau bawah) untuk maju, mundur, ganti '
              'kecepatan, salin, atau bagikan teks. Getaran dua kali berarti berhasil, getaran '
              'panjang berarti perlu dicoba lagi.',
        ),
        gap12,
        const _Section(
          color: AppColors.paper,
          tag: 'STANDAR',
          title: 'Aksesibilitas yang Diterapkan',
          body:
              'Kontras warna WCAG AA/AAA (teks gelap di lime 15,5:1). Target sentuh minimal 48dp, '
              'tombol utama 80 sampai 220dp. Teks mengikuti ukuran huruf sistem hingga 200%. '
              'Animasi berhenti jika "kurangi animasi" aktif. Audio memiliki transkrip teks. '
              'Fokus papan ketik dan switch access terlihat jelas.',
        ),
        gap16,
        Center(
          child: Text(
            'Versi $version${Env.isDemo ? ' · Mode Demo' : ''}',
            style: AppText.inter(12.5, weight: AppText.semiBold, color: AppColors.zinc400),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.color,
    required this.tag,
    required this.title,
    required this.body,
    this.tagColor = AppColors.ink,
    this.tagText = AppColors.lime,
    this.titleColor = AppColors.ink,
    this.bodyColor = AppColors.ink,
  });

  final Color color;
  final String tag;
  final String title;
  final String body;
  final Color tagColor;
  final Color tagText;
  final Color titleColor;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TagPill(tag, color: tagColor, textColor: tagText),
          const SizedBox(height: 10),
          Semantics(
            header: true,
            child: Text(
              title,
              style: AppText.inter(18, weight: AppText.extraBold, color: titleColor),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: AppText.inter(14.5, weight: AppText.medium, color: bodyColor, height: 21),
          ),
        ],
      ),
    );
  }
}
