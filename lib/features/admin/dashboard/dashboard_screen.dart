import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/env.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/providers.dart';
import '../admin_widgets.dart';

/// 02 / Dasbor Pengelola.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(literaturListProvider).whenOrNull(data: (l) => l.length);
    final me = ref.watch(currentPengelolaProvider).value;

    return AdminScaffold(
      tab: AdminTab.dasbor,
      children: [
        Row(
          children: [
            _TopPill(
              label: 'Keluar',
              semanticLabel: 'Keluar ke mode pembaca',
              color: AppColors.surfaceDark,
              textColor: AppColors.paper,
              border: AppColors.outlineMuted,
              onTap: () => context.go('/'),
            ),
            const Expanded(
              child: Center(
                child: ScriptTitle(plain: 'Dasbor', script: 'Admin', size: 20),
              ),
            ),
            _TopPill(
              label: 'Profil',
              semanticLabel: 'Profil saya',
              color: AppColors.orchid,
              textColor: AppColors.ink,
              onTap: () => context.go('/admin/profil'),
            ),
          ],
        ),
        if (Env.isDemo) ...[
          gap12,
          const TagPill('MODE DEMO · DATA TIDAK TERSIMPAN PERMANEN', color: AppColors.surfaceDark),
        ],
        gap16,
        Semantics(
          container: true,
          label: count == null ? 'Menghitung jumlah buku' : '$count buku suara aktif di katalog',
          child: Container(
            height: 192,
            decoration: BoxDecoration(
              color: AppColors.lime,
              borderRadius: BorderRadius.circular(28),
            ),
            padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ExcludeSemantics(child: TagPill('JUMLAH BUKU LITERATUR')),
                      const SizedBox(height: 6),
                      ExcludeSemantics(
                        child: Text(
                          count == null ? '...' : '$count',
                          style: AppText.inter(40, weight: AppText.black, letterSpacing: -1.5),
                        ),
                      ),
                      ExcludeSemantics(
                        child: Text(
                          'Buku suara aktif di katalog',
                          style: AppText.inter(12.5, weight: AppText.bold),
                        ),
                      ),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: () => context.push('/tentang'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.paper,
                          foregroundColor: AppColors.ink,
                          side: const BorderSide(color: AppColors.ink, width: 1.5),
                          minimumSize: const Size(48, 44),
                          shape: const StadiumBorder(),
                          textStyle: AppText.inter(12.5, weight: AppText.extraBold),
                        ),
                        child: const Text('Tentang Aplikasi ->'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 132, child: Illustration('studio_mic')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Semantics(
            header: true,
            child: Text(
              'KELOLA FITUR UTAMA',
              style: AppText.inter(
                11.5,
                weight: AppText.extraBold,
                color: AppColors.zinc300,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
        gap12,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _ManageCard(
                  color: AppColors.orchid,
                  title: 'Literatur',
                  body: 'Sumber buku, sampul & kode QR',
                  link: 'Kelola ->',
                  glyph: Container(
                    width: 14,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.lime,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  onTap: () => context.go('/admin/literatur'),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _ManageCard(
                  color: AppColors.paper,
                  title: 'Pengelola',
                  body: 'Basis data pengguna & akun admin',
                  bodyColor: AppColors.textMuted2,
                  link: 'Pengaturan ->',
                  glyph: Container(
                    width: 16,
                    height: 16,
                    decoration: const BoxDecoration(
                      color: AppColors.orchid,
                      shape: BoxShape.circle,
                    ),
                  ),
                  onTap: () => context.go('/admin/pengelola'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outlineDark, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'AKSI CEPAT STUDIO',
                  style: AppText.inter(
                    11,
                    weight: AppText.extraBold,
                    color: AppColors.lime,
                    letterSpacing: 1,
                  ),
                ),
              ),
              gap12,
              _QuickButton(
                label: '+ Tambah Literatur Baru',
                semanticLabel: 'Tambah literatur baru',
                color: AppColors.lime,
                textColor: AppColors.ink,
                onTap: () => context.push('/admin/literatur/baru'),
              ),
              gap12,
              _QuickButton(
                label: me?.isUtama == true
                    ? '+ Tambah Pengelola / Ubah Profil ->'
                    : 'Ubah Profil Saya ->',
                semanticLabel: me?.isUtama == true ? 'Tambah pengelola' : 'Ubah profil saya',
                color: AppColors.ink,
                textColor: AppColors.paper,
                border: AppColors.outlineMuted,
                onTap: () => me?.isUtama == true
                    ? context.push('/admin/pengelola/baru')
                    : context.go('/admin/profil'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TopPill extends StatelessWidget {
  const _TopPill({
    required this.label,
    required this.semanticLabel,
    required this.color,
    required this.textColor,
    required this.onTap,
    this.border,
  });

  final String label;
  final String semanticLabel;
  final Color color;
  final Color textColor;
  final Color? border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: FilledButton(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          minimumSize: const Size(66, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: StadiumBorder(side: border == null ? BorderSide.none : BorderSide(color: border!)),
          textStyle: AppText.inter(12.5, weight: AppText.extraBold),
        ),
        child: Text(label),
      ),
    );
  }
}

class _ManageCard extends StatelessWidget {
  const _ManageCard({
    required this.color,
    required this.title,
    required this.body,
    required this.link,
    required this.glyph,
    required this.onTap,
    this.bodyColor = AppColors.ink,
  });

  final Color color;
  final String title;
  final String body;
  final String link;
  final Widget glyph;
  final VoidCallback onTap;
  final Color bodyColor;

  @override
  Widget build(BuildContext context) {
    return TapZone(
      label: title,
      hint: body,
      color: color,
      radius: 24,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconDisc(size: 48, child: glyph),
            const SizedBox(height: 12),
            Text(title, style: AppText.inter(20, weight: AppText.extraBold)),
            const SizedBox(height: 4),
            Text(
              body,
              style: AppText.inter(13, weight: AppText.semiBold, color: bodyColor, height: 17),
            ),
            const SizedBox(height: 14),
            Text(link, style: AppText.inter(12.5, weight: AppText.extraBold)),
          ],
        ),
      ),
    );
  }
}

class _QuickButton extends StatelessWidget {
  const _QuickButton({
    required this.label,
    required this.semanticLabel,
    required this.color,
    required this.textColor,
    required this.onTap,
    this.border,
  });

  final String label;
  final String semanticLabel;
  final Color color;
  final Color textColor;
  final Color? border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapZone(
      label: semanticLabel,
      color: color,
      radius: 20,
      border: border == null ? null : BorderSide(color: border!),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Text(
          label,
          style: AppText.inter(15, weight: AppText.extraBold, color: textColor),
        ),
      ),
    );
  }
}
