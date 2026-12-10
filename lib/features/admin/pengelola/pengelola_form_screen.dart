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

/// 06 / Tambah Pengelola (dan Edit Akun bila [id] diisi). Khusus Admin Utama.
class PengelolaFormScreen extends ConsumerStatefulWidget {
  const PengelolaFormScreen({super.key, this.id});
  final String? id;

  @override
  ConsumerState<PengelolaFormScreen> createState() => _PengelolaFormScreenState();
}

class _PengelolaFormScreenState extends ConsumerState<PengelolaFormScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _hp = TextEditingController();
  final _password = TextEditingController();
  JenisKelamin? _gender;
  var _peran = PeranPengelola.operator;
  Pengelola? _existing;
  bool _loaded = false;
  bool _reveal = false;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.id != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      ref.read(pengelolaRepositoryProvider).fetchById(widget.id!).then((p) {
        if (!mounted) return;
        setState(() {
          _existing = p;
          _loaded = true;
          if (p != null) {
            _nama.text = p.nama;
            _email.text = p.email;
            _hp.text = p.noHp ?? '';
            _gender = p.jenisKelamin;
            _peran = p.peran;
          }
        });
      });
    } else {
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _hp.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) {
      setState(() => _error = 'Periksa kembali kolom yang ditandai merah.');
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(pengelolaRepositoryProvider);
    try {
      if (_existing != null) {
        await repo.update(
          _existing!.copyWith(
            nama: _nama.text.trim(),
            noHp: _hp.text.trim(),
            jenisKelamin: _gender,
            peran: _peran,
          ),
        );
      } else {
        await repo.create(
          PengelolaDraft(
            nama: _nama.text.trim(),
            email: _email.text.trim(),
            noHp: _hp.text.trim(),
            jenisKelamin: _gender!,
            peran: _peran,
            password: _password.text,
          ),
        );
      }
      ref.invalidate(pengelolaListProvider);
      if (!mounted) return;
      showNeoSnack(context, _isEdit ? 'Akun diperbarui.' : 'Pengelola baru didaftarkan.');
      context.canPop() ? context.pop() : context.go('/admin/pengelola');
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.lime)),
      );
    }
    return AdminScaffold(
      tab: AdminTab.pengelola,
      bottom: PillButton(
        label: _isEdit ? 'Simpan Akun Pengelola' : 'Daftarkan Pengelola',
        onPressed: _save,
        loading: _saving,
      ),
      children: [
        AdminTitleBar(plain: _isEdit ? 'Edit' : 'Tambah', script: 'Pengelola'),
        gap12,
        Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          decoration: BoxDecoration(
            color: AppColors.orchid,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TagPill(_isEdit ? 'UBAH AKUN' : 'AKUN BARU'),
              const SizedBox(height: 8),
              Text(switch (_peran) {
                PeranPengelola.utama => 'Admin Utama dapat mengelola literatur, QR, dan tim',
                PeranPengelola.operator => 'Operator dapat mengelola seluruh literatur & QR',
                PeranPengelola.kontributor => 'Kontributor dapat menambah & mengubah literaturnya',
              }, style: AppText.inter(13, weight: AppText.bold)),
            ],
          ),
        ),
        gap12,
        Form(
          key: _form,
          child: FormCard(
            children: [
              NeoField(
                label: 'Nama Lengkap',
                required: true,
                controller: _nama,
                hint: 'Contoh: Andi Nugraha',
              ),
              NeoField(
                label: 'Surel / Email',
                required: true,
                controller: _email,
                enabled: !_isEdit,
                hint: 'nama@liditune.id',
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
              ),
              NeoField(
                label: 'Nomor HP',
                required: true,
                controller: _hp,
                hint: '081234567890',
                keyboardType: TextInputType.phone,
                validator: validatePhone,
              ),
              NeoDropdown<JenisKelamin>(
                label: 'Jenis Kelamin',
                required: true,
                value: _gender,
                hint: 'Pilih Jenis Kelamin',
                items: JenisKelamin.values,
                itemLabel: (j) => j.label,
                onChanged: (v) => setState(() => _gender = v),
              ),
              NeoDropdown<PeranPengelola>(
                label: 'Peran',
                required: true,
                value: _peran,
                items: PeranPengelola.values,
                itemLabel: (p) => p.label,
                onChanged: (v) => setState(() => _peran = v ?? _peran),
              ),
              if (!_isEdit)
                NeoField(
                  label: 'Kata Sandi',
                  required: true,
                  controller: _password,
                  obscure: !_reveal,
                  hint: 'Minimal 8 karakter',
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  validator: validatePassword,
                  suffix: RevealButton(
                    revealed: _reveal,
                    onPressed: () => setState(() => _reveal = !_reveal),
                  ),
                ),
              Text(
                _isEdit
                    ? 'Surel tidak dapat diubah. Hapus dan buat akun baru jika surel berganti.'
                    : 'Semua kolom * wajib diisi untuk akun baru.',
                style: AppText.inter(12, weight: AppText.semiBold, color: AppColors.textMuted),
              ),
              if (_error != null) ...[
                gap12,
                Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: AppText.inter(13.5, weight: AppText.bold, color: AppColors.danger),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!_isEdit) ...[
          gap12,
          Center(
            child: Text(
              'Akun baru langsung aktif setelah didaftarkan.',
              style: AppText.inter(12.5, weight: AppText.semiBold, color: AppColors.zinc300),
            ),
          ),
        ],
      ],
    );
  }
}
