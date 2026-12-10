import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/models/pengelola.dart';
import '../../../data/providers.dart';
import '../../../data/repositories.dart';
import '../admin_widgets.dart';

Future<void> signOutAdmin(BuildContext context, WidgetRef ref) async {
  final ok = await confirmDialog(
    context,
    title: 'Keluar Akun Admin?',
    message: 'Anda perlu masuk lagi untuk membuka Studio. Aplikasi kembali ke mode pembaca.',
    confirmLabel: 'Keluar',
    destructive: false,
  );
  if (!ok) return;
  await ref.read(authRepositoryProvider).signOut();
  ref.invalidate(currentPengelolaProvider);
  if (context.mounted) context.go('/');
}

/// 05 / Tim Pengelola.
class PengelolaScreen extends ConsumerWidget {
  const PengelolaScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Pengelola p) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus Akun?',
      message: 'Akun ${p.nama} (${p.email}) akan dihapus dan tidak bisa masuk ke Studio lagi.',
      confirmLabel: 'Hapus Akun',
    );
    if (!ok) return;
    try {
      await ref.read(pengelolaRepositoryProvider).delete(p.id);
      ref.invalidate(pengelolaListProvider);
      if (context.mounted) showNeoSnack(context, 'Akun ${p.nama} dihapus.');
    } on AppException catch (e) {
      if (context.mounted) showNeoSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentPengelolaProvider).value;
    final list = ref.watch(pengelolaListProvider);
    final isUtama = me?.isUtama ?? false;

    return AdminScaffold(
      dark: false,
      tab: AdminTab.pengelola,
      children: [
        AdminLightTitle(
          'Tim Pengelola',
          trailing: isUtama
              ? Semantics(
                  button: true,
                  label: 'Tambah admin',
                  excludeSemantics: true,
                  child: FilledButton(
                    onPressed: () => context.push('/admin/pengelola/baru'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      foregroundColor: AppColors.lime,
                      minimumSize: const Size(84, 48),
                      shape: const StadiumBorder(),
                      textStyle: AppText.inter(13, weight: AppText.extraBold),
                    ),
                    child: const Text('+ Admin'),
                  ),
                )
              : null,
        ),
        gap16,
        if (me != null)
          Semantics(
            container: true,
            label: 'Sesi aktif. ${me.nama}, ${me.email}, ${me.peran.label}.',
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PengelolaAvatar(pengelola: me, size: 54),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ExcludeSemantics(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SESI AKTIF',
                                style: AppText.inter(
                                  11,
                                  weight: AppText.extraBold,
                                  color: AppColors.lime,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                me.nama,
                                style: AppText.inter(
                                  16,
                                  weight: AppText.extraBold,
                                  color: AppColors.paper,
                                ),
                              ),
                              Text(
                                me.email,
                                style: AppText.inter(
                                  12.5,
                                  weight: AppText.medium,
                                  color: AppColors.zinc300,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      FilledButton(
                        onPressed: () => context.go('/admin/profil'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.lime,
                          foregroundColor: AppColors.ink,
                          minimumSize: const Size(48, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: const StadiumBorder(),
                          textStyle: AppText.inter(12.5, weight: AppText.extraBold),
                        ),
                        child: const Text('Profil Saya'),
                      ),
                    ],
                  ),
                  gap12,
                  ExcludeSemantics(
                    child: Text(
                      isUtama
                          ? 'Hak akses penuh · Katalog & Tim Admin'
                          : '${me.peran.label} · ${me.peran.name == 'operator' ? 'Seluruh katalog' : 'Literatur buatan sendiri'}',
                      style: AppText.inter(12, weight: AppText.semiBold, color: AppColors.zinc400),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Daftar Pengelola Terdaftar',
                  style: AppText.inter(15, weight: AppText.extraBold),
                ),
              ),
            ),
            const Sticker(
              angle: 0.06,
              color: AppColors.lime,
              radius: 6,
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text(
                'AKTIF',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w800,
                  fontSize: 10.5,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
        gap12,
        ...list.when(
          loading: () => [
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: AppColors.ink),
              ),
            ),
          ],
          error: (e, _) => [Text('$e', style: AppText.inter(14, color: AppColors.danger))],
          data: (all) {
            final others = all.where((p) => p.id != me?.id).toList();
            if (others.isEmpty) {
              return [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Belum ada pengelola lain.',
                    style: AppText.inter(
                      14.5,
                      weight: AppText.semiBold,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ];
            }
            return [
              for (final (i, p) in others.indexed) ...[
                _PengelolaCard(
                  pengelola: p,
                  index: i,
                  canManage: isUtama,
                  onEdit: () => context.push('/admin/pengelola/${p.id}'),
                  onDelete: () => _delete(context, ref, p),
                ),
                gap16,
              ],
            ];
          },
        ),
        gap8,
        PillButton(
          label: 'Keluar dari Panel Pengelola',
          color: AppColors.paper,
          textColor: AppColors.danger,
          border: const BorderSide(color: AppColors.danger, width: 2),
          height: 54,
          fontSize: 15,
          onPressed: () => signOutAdmin(context, ref),
        ),
        gap12,
        Center(
          child: TextButton(
            onPressed: () => context.push('/tentang'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.ink,
              minimumSize: const Size(48, 48),
              textStyle: AppText.inter(13.5, weight: AppText.bold),
            ),
            child: const Text('Tentang Liditune & Panduan Aksesibilitas ->'),
          ),
        ),
      ],
    );
  }
}

class _PengelolaCard extends StatelessWidget {
  const _PengelolaCard({
    required this.pengelola,
    required this.index,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
  });

  final Pengelola pengelola;
  final int index;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = pengelola;
    final striped = index.isOdd;
    return Semantics(
      container: true,
      label: '${p.nama}, ${p.email}, ${p.peran.label}.',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: striped ? AppColors.zinc100 : AppColors.paper,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.ink, width: striped ? 1.5 : 2),
        ),
        child: Column(
          children: [
            ExcludeSemantics(
              child: Row(
                children: [
                  PengelolaAvatar(pengelola: p, color: avatarColorFor(index), bordered: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.nama, style: AppText.inter(16, weight: AppText.extraBold)),
                        const SizedBox(height: 4),
                        Text(
                          '${p.email} · ${p.peran.label}',
                          style: AppText.inter(
                            13,
                            weight: AppText.medium,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (canManage) ...[
              gap16,
              Row(
                children: [
                  Expanded(
                    child: ActionChipButton(
                      label: 'Edit Akun',
                      semanticLabel: 'Edit akun ${p.nama}',
                      color: AppColors.success,
                      onPressed: onEdit,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ActionChipButton(
                      label: 'Hapus Akun',
                      semanticLabel: 'Hapus akun ${p.nama}',
                      color: AppColors.danger,
                      onPressed: onDelete,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
