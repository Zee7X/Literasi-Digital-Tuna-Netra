import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/models/literatur.dart';
import '../../../data/models/pengelola.dart';
import '../../../data/providers.dart';
import '../../../data/repositories.dart';
import '../admin_widgets.dart';
import '../pengelola/pengelola_screen.dart';

/// 07 / Profil Pengelola.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _hp = TextEditingController();
  JenisKelamin? _gender;
  String? _filledFor;
  bool _saving = false;
  bool _photoBusy = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _hp.dispose();
    super.dispose();
  }

  void _fill(Pengelola me) {
    if (_filledFor == me.id) return;
    _filledFor = me.id;
    _nama.text = me.nama;
    _email.text = me.email;
    _hp.text = me.noHp ?? '';
    _gender = me.jenisKelamin;
  }

  Future<void> _save(Pengelola me) async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(pengelolaRepositoryProvider)
          .update(
            me.copyWith(nama: _nama.text.trim(), noHp: _hp.text.trim(), jenisKelamin: _gender),
          );
      ref
        ..invalidate(currentPengelolaProvider)
        ..invalidate(pengelolaListProvider);
      if (mounted) showNeoSnack(context, 'Profil disimpan.');
    } on AppException catch (e) {
      if (mounted) showNeoSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePhoto(Pengelola me) async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _photoBusy = true);
    try {
      final bytes = await file.readAsBytes();
      var ext = file.name.split('.').last.toLowerCase();
      if (!['png', 'jpg', 'jpeg', 'webp'].contains(ext)) ext = 'jpg';
      await ref
          .read(pengelolaRepositoryProvider)
          .uploadAvatar(
            me,
            UploadFile(
              bytes: bytes,
              fileName: 'avatar.$ext',
              contentType: ext == 'png' ? 'image/png' : 'image/jpeg',
            ),
          );
      ref.invalidate(currentPengelolaProvider);
      if (mounted) showNeoSnack(context, 'Foto profil diperbarui.');
    } on AppException catch (e) {
      if (mounted) showNeoSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _removePhoto(Pengelola me) async {
    if (me.avatarUrl == null) {
      showNeoSnack(context, 'Belum ada foto profil.');
      return;
    }
    final ok = await confirmDialog(
      context,
      title: 'Hapus Foto?',
      message: 'Foto profil akan dihapus.',
      confirmLabel: 'Hapus',
    );
    if (!ok) return;
    setState(() => _photoBusy = true);
    try {
      await ref.read(pengelolaRepositoryProvider).removeAvatar(me);
      ref.invalidate(currentPengelolaProvider);
    } on AppException catch (e) {
      if (mounted) showNeoSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(currentPengelolaProvider);
    final me = async.value;
    if (me == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.lime)),
      );
    }
    _fill(me);
    return AdminScaffold(
      tab: AdminTab.profil,
      bottom: Column(
        children: [
          PillButton(
            label: 'Simpan Perubahan Profil',
            onPressed: () => _save(me),
            loading: _saving,
          ),
          gap12,
          PillButton(
            label: 'Keluar Akun Admin ->',
            color: AppColors.surfaceDark,
            textColor: AppColors.paper,
            border: const BorderSide(color: AppColors.outlineMuted),
            height: 48,
            fontSize: 14,
            onPressed: () => signOutAdmin(context, ref),
          ),
        ],
      ),
      children: [
        const AdminTitleBar(plain: 'Profil', script: 'Pengelola', scriptColor: AppColors.orchid),
        gap16,
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outlineDark, width: 1.5),
          ),
          child: Row(
            children: [
              PengelolaAvatar(pengelola: me, size: 76),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      me.nama,
                      style: AppText.inter(16, weight: AppText.extraBold, color: AppColors.paper),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${me.peran.label} · Akun Terverifikasi',
                      style: AppText.inter(12.5, weight: AppText.medium, color: AppColors.zinc300),
                    ),
                    gap8,
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SmallPill(
                          label: 'Ubah Foto',
                          color: AppColors.lime,
                          textColor: AppColors.ink,
                          onTap: _photoBusy ? null : () => _changePhoto(me),
                        ),
                        _SmallPill(
                          label: 'Hapus Foto',
                          color: AppColors.danger,
                          textColor: AppColors.paper,
                          onTap: _photoBusy ? null : () => _removePhoto(me),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        gap16,
        Form(
          key: _form,
          child: FormCard(
            children: [
              NeoField(label: 'Nama Lengkap', required: true, controller: _nama),
              NeoField(label: 'Surel Pengelola', controller: _email, enabled: false),
              NeoField(
                label: 'Nomor HP',
                controller: _hp,
                hint: '081234567890',
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty) ? null : validatePhone(v),
              ),
              NeoDropdown<JenisKelamin>(
                label: 'Jenis Kelamin',
                value: _gender,
                hint: 'Pilih Jenis Kelamin',
                items: JenisKelamin.values,
                itemLabel: (j) => j.label,
                onChanged: (v) => setState(() => _gender = v),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => context.push('/admin/profil/sandi'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(48, 44),
                      textStyle: AppText.inter(13.5, weight: AppText.extraBold),
                    ),
                    child: const Text('Ganti Kata Sandi ->'),
                  ),
                  const Spacer(),
                  const TagPill('KEAMANAN', color: AppColors.orchid, textColor: AppColors.ink),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SmallPill extends StatelessWidget {
  const _SmallPill({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: color,
        foregroundColor: textColor,
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: const StadiumBorder(),
        textStyle: AppText.inter(12.5, weight: AppText.extraBold),
      ),
      child: Text(label),
    );
  }
}
