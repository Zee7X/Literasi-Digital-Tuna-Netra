import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/providers.dart';
import '../../../data/repositories.dart';
import '../admin_widgets.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _reveal = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .changePassword(currentPassword: _old.text, newPassword: _new.text);
      if (!mounted) return;
      showNeoSnack(context, 'Kata sandi berhasil diganti.');
      context.canPop() ? context.pop() : context.go('/admin/profil');
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reveal = RevealButton(
      revealed: _reveal,
      onPressed: () => setState(() => _reveal = !_reveal),
    );
    return AdminScaffold(
      tab: AdminTab.profil,
      bottom: PillButton(label: 'Simpan Kata Sandi Baru', onPressed: _save, loading: _saving),
      children: [
        const AdminTitleBar(plain: 'Ganti', script: 'Kata Sandi', scriptColor: AppColors.orchid),
        gap16,
        Form(
          key: _form,
          child: AutofillGroup(
            child: FormCard(
              children: [
                NeoField(
                  label: 'Kata Sandi Lama',
                  required: true,
                  controller: _old,
                  obscure: !_reveal,
                  autofillHints: const [AutofillHints.password],
                  suffix: reveal,
                ),
                NeoField(
                  label: 'Kata Sandi Baru',
                  required: true,
                  controller: _new,
                  obscure: !_reveal,
                  hint: 'Minimal 8 karakter',
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (v) {
                    final base = validatePassword(v);
                    if (base != null) return base;
                    if (v == _old.text) return 'Kata sandi baru harus berbeda dari yang lama.';
                    return null;
                  },
                ),
                NeoField(
                  label: 'Ulangi Kata Sandi Baru',
                  required: true,
                  controller: _confirm,
                  obscure: !_reveal,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                  validator: (v) => v != _new.text ? 'Kata sandi baru tidak sama.' : null,
                ),
                Text(
                  'Gunakan gabungan beberapa kata yang mudah Anda ingat dan sulit ditebak orang lain.',
                  style: AppText.inter(
                    12,
                    weight: AppText.semiBold,
                    color: AppColors.textMuted,
                    height: 17,
                  ),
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
        ),
      ],
    );
  }
}
