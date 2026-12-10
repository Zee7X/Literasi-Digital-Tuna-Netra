import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/models/literatur.dart';
import '../../../data/models/pengelola.dart';
import '../../../data/providers.dart';
import '../../../data/repositories.dart';
import '../admin_widgets.dart';
import 'qr_dialog.dart';

/// Kontributor hanya boleh mengubah / menghapus literatur buatannya.
bool canManageLiteratur(Pengelola? me, Literatur item) {
  if (me == null) return false;
  if (me.peran != PeranPengelola.kontributor) return true;
  return item.createdBy == me.id;
}

/// 03 / Kelola Literatur.
class LiteraturAdminScreen extends ConsumerStatefulWidget {
  const LiteraturAdminScreen({super.key});

  @override
  ConsumerState<LiteraturAdminScreen> createState() => _LiteraturAdminScreenState();
}

class _LiteraturAdminScreenState extends ConsumerState<LiteraturAdminScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _delete(Literatur item) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus Literatur?',
      message:
          '"${item.judul}" beserta sampul dan audionya akan dihapus permanen. '
          'Kode QR yang sudah dicetak tidak akan berfungsi lagi.',
      confirmLabel: 'Hapus',
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(literaturRepositoryProvider).delete(item);
      ref.invalidate(literaturListProvider);
      if (mounted) showNeoSnack(context, '"${item.judul}" dihapus.');
    } on AppException catch (e) {
      if (mounted) showNeoSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(literaturListProvider);
    final me = ref.watch(currentPengelolaProvider).value;
    final q = _query.toLowerCase();

    return AdminScaffold(
      dark: false,
      tab: AdminTab.literatur,
      children: [
        AdminLightTitle(
          'Kelola Literatur',
          trailing: Semantics(
            button: true,
            label: 'Tambah literatur baru',
            excludeSemantics: true,
            child: FilledButton(
              onPressed: () => context.push('/admin/literatur/baru'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.lime,
                foregroundColor: AppColors.ink,
                minimumSize: const Size(82, 48),
                shape: const StadiumBorder(side: BorderSide(color: AppColors.ink, width: 1.5)),
                textStyle: AppText.inter(13.5, weight: AppText.extraBold),
              ),
              child: const Text('+ Baru'),
            ),
          ),
        ),
        gap16,
        Semantics(
          label: 'Cari judul buku atau narator',
          textField: true,
          child: TextField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v.trim()),
            textInputAction: TextInputAction.search,
            style: AppText.inter(15, weight: AppText.semiBold),
            decoration: neoInputDecoration(hint: 'Cari judul buku atau narator...').copyWith(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: AppColors.ink, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: AppColors.orchid, width: 3),
              ),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.ink),
            ),
          ),
        ),
        gap16,
        ...async.when(
          loading: () => [
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(color: AppColors.ink),
              ),
            ),
          ],
          error: (e, _) => [
            Text('$e', style: AppText.inter(15, color: AppColors.danger)),
            gap12,
            PillButton(
              label: 'Coba Lagi',
              color: AppColors.ink,
              textColor: AppColors.lime,
              onPressed: () => ref.invalidate(literaturListProvider),
            ),
          ],
          data: (items) {
            final filtered = items
                .where(
                  (l) =>
                      q.isEmpty ||
                      l.judul.toLowerCase().contains(q) ||
                      l.narator.toLowerCase().contains(q),
                )
                .toList();
            if (filtered.isEmpty) {
              return [
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      items.isEmpty
                          ? 'Katalog masih kosong. Tambahkan literatur pertama dengan tombol + Baru.'
                          : 'Tidak ada literatur yang cocok dengan "$_query".',
                      textAlign: TextAlign.center,
                      style: AppText.inter(
                        15,
                        weight: AppText.semiBold,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
              ];
            }
            return [
              for (final (i, item) in filtered.indexed) ...[
                _LiteraturCard(
                  item: item,
                  index: i,
                  canManage: canManageLiteratur(me, item),
                  onEdit: () => context.push('/admin/literatur/${item.id}'),
                  onDelete: () => _delete(item),
                  onQr: () => showLiteraturQr(context, item),
                ),
                gap16,
              ],
            ];
          },
        ),
      ],
    );
  }
}

class _LiteraturCard extends StatelessWidget {
  const _LiteraturCard({
    required this.item,
    required this.index,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
    required this.onQr,
  });

  final Literatur item;
  final int index;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onQr;

  @override
  Widget build(BuildContext context) {
    final thumbColors = [
      (AppColors.lime, AppColors.ink),
      (AppColors.orchid, AppColors.ink),
      (AppColors.ink, AppColors.lime),
    ];
    final (bg, fg) = thumbColors[index % thumbColors.length];
    final striped = index % 3 == 2;
    final media = item.hasAudio ? 'Audio ${_ext(item.audioPath ?? item.audioUrl)}' : 'Narasi TTS';
    return Semantics(
      container: true,
      label: '${item.babLabel}, ${item.judul}. ${item.narator}. $media. ${item.kategori.label}.',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: striped ? AppColors.zinc100 : AppColors.paper,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.ink, width: striped ? 1.5 : 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                      border: bg == AppColors.ink
                          ? null
                          : Border.all(color: AppColors.ink, width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: NetImage(
                      url: item.coverUrl,
                      fallback: Center(
                        child: Text(
                          item.babLabel,
                          style: AppText.inter(12, weight: AppText.black, color: fg),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(item.judul, style: AppText.inter(16, weight: AppText.extraBold)),
                        const SizedBox(height: 6),
                        Text(
                          '${item.narator} · $media',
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
            gap16,
            Row(
              children: [
                Expanded(
                  flex: 116,
                  child: ActionChipButton(
                    label: 'Edit',
                    semanticLabel: 'Edit ${item.judul}',
                    color: AppColors.success,
                    onPressed: canManage ? onEdit : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 116,
                  child: ActionChipButton(
                    label: 'Hapus',
                    semanticLabel: 'Hapus ${item.judul}',
                    color: AppColors.danger,
                    onPressed: canManage ? onDelete : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 66,
                  child: ActionChipButton(
                    label: 'QR',
                    semanticLabel: 'Kode QR ${item.judul}',
                    color: AppColors.ink,
                    textColor: AppColors.lime,
                    onPressed: onQr,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _ext(String? path) {
    final p = (path ?? '').split('?').first;
    final dot = p.lastIndexOf('.');
    if (dot < 0 || p.length - dot > 5) return 'MP3';
    return p.substring(dot + 1).toUpperCase();
  }
}
