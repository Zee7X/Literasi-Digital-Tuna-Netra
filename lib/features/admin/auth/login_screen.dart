import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/a11y/announcer.dart';
import '../../../core/config/env.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/neo_widgets.dart';
import '../../../data/providers.dart';
import '../../../data/repositories.dart';
import '../admin_widgets.dart';

/// 01 / Masuk Pengelola. Hanya bisa dicapai lewat pemicu tersembunyi,
/// deep link `liditune://admin`, atau QR admin.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _reveal = false;
  bool _loading = false;
  String? _error;

  // Jeda bertahap setelah 5 kali gagal (perlindungan tambahan di sisi aplikasi).
  int _failures = 0;
  DateTime? _lockedUntil;

  @override
  void initState() {
    super.initState();
    // Pembaca tunanetra yang tak sengaja masuk tidak mendengar "login",
    // hanya pesan netral dan cara kembali.
    ref.read(announcerProvider).stop();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final locked = _lockedUntil;
    if (locked != null && DateTime.now().isBefore(locked)) {
      final s = locked.difference(DateTime.now()).inSeconds + 1;
      setState(() => _error = 'Terlalu banyak percobaan. Coba lagi dalam $s detik.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final auth = ref.read(authRepositoryProvider);
    try {
      await auth.signIn(email: _email.text, password: _password.text);
      final uid = auth.currentUserId;
      final profile = uid == null
          ? null
          : await ref.read(pengelolaRepositoryProvider).fetchById(uid);
      if (profile == null) {
        await auth.signOut();
        throw const AppException('Akun ini tidak terdaftar sebagai pengelola Liditune.');
      }
      _failures = 0;
      ref.invalidate(currentPengelolaProvider);
      unawaited(ref.read(announcerProvider).haptic(HapticCue.success));
      if (mounted) context.go('/admin');
    } on AppException catch (e) {
      _failures++;
      if (_failures >= 5) {
        _lockedUntil = DateTime.now().add(Duration(seconds: 30 * (_failures - 4)));
      }
      unawaited(ref.read(announcerProvider).haptic(HapticCue.error));
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgot() async {
    final controller = TextEditingController(text: _email.text);
    final email = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Reset Kata Sandi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Tautan untuk membuat kata sandi baru akan dikirim ke surel pengelola.'),
            const SizedBox(height: 14),
            Semantics(
              label: 'Surel pengelola',
              child: TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                style: AppText.inter(15, weight: AppText.semiBold),
                decoration: neoInputDecoration(hint: 'pengelola@liditune.id'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.ink,
              minimumSize: const Size(88, 48),
            ),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: AppColors.lime,
              minimumSize: const Size(88, 48),
            ),
            child: const Text('Kirim Tautan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (email == null || email.isEmpty || !mounted) return;
    final invalid = validateEmail(email);
    if (invalid != null) {
      showNeoSnack(context, invalid, error: true);
      return;
    }
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(email);
      if (mounted) {
        showNeoSnack(context, 'Jika surel terdaftar, tautan reset sudah dikirim.');
      }
    } on AppException catch (e) {
      if (mounted) showNeoSnack(context, e.message, error: true);
    }
  }

  void _contactAdmin() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Lupa Akses Akun'),
        content: const Text(
          'Akun pengelola dibuat oleh Admin Utama di menu Tim Pengelola. '
          'Hubungi Admin Utama organisasi Anda untuk membuat ulang akses atau '
          'mengubah peran akun.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.ink,
              foregroundColor: AppColors.lime,
              minimumSize: const Size(88, 48),
            ),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: AutofillGroup(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Row(
                  children: [
                    BackCircleButton(onPressed: () => context.go('/')),
                    const Spacer(),
                    Transform.rotate(
                      angle: 0.05,
                      child: const TagPill(
                        'AKSES PENGELOLA',
                        color: AppColors.orchid,
                        textColor: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  label: 'Masuk Panel Pengelola',
                  excludeSemantics: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Masuk Panel',
                        style: AppText.inter(
                          34,
                          weight: AppText.extraBold,
                          color: AppColors.paper,
                          letterSpacing: -1.5,
                        ),
                      ),
                      Transform.rotate(
                        angle: -0.04,
                        child: Text('Pengelola', style: AppText.script(36, color: AppColors.lime)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kelola katalog literatur suara, QR kode, dan akun admin Liditune.',
                  style: AppText.inter(
                    14,
                    weight: AppText.medium,
                    color: AppColors.zinc300,
                    height: 20,
                  ),
                ),
                const SizedBox(height: 20),
                if (Env.isDemo) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceDark,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.lime, width: 1.5),
                    ),
                    child: Text(
                      'Mode demo (belum terhubung Supabase).\n'
                      'Surel: ${Env.demoAdminEmail}\nKata sandi: ${Env.demoAdminPassword}',
                      style: AppText.inter(
                        13,
                        weight: AppText.bold,
                        color: AppColors.paper,
                        height: 19,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                FormCard(
                  children: [
                    NeoField(
                      label: 'Surel Pengelola',
                      controller: _email,
                      hint: 'pengelola@liditune.id',
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email, AutofillHints.username],
                      validator: validateEmail,
                    ),
                    NeoField(
                      label: 'Kata Sandi',
                      controller: _password,
                      obscure: !_reveal,
                      hint: 'Kata sandi',
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      validator: (v) => (v == null || v.isEmpty) ? 'Kata sandi wajib diisi.' : null,
                      suffix: RevealButton(
                        revealed: _reveal,
                        onPressed: () => setState(() => _reveal = !_reveal),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: _forgot,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.ink,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(48, 44),
                          textStyle: AppText.inter(13.5, weight: AppText.extraBold),
                        ),
                        child: const Text('Lupa kata sandi? Reset via surel ->'),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 4),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: AppText.inter(13.5, weight: AppText.bold, color: AppColors.danger),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    PillButton(
                      label: 'Masuk ke Panel',
                      onPressed: _submit,
                      loading: _loading,
                      height: 60,
                      fontSize: 17,
                      border: const BorderSide(color: AppColors.ink, width: 2),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.secureDot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Sesi aman · Khusus pengelola terdaftar',
                            style: AppText.inter(
                              12.5,
                              weight: AppText.semiBold,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MODE PENGELOLA', style: AppText.inter(13, color: AppColors.paper)),
                      TextButton(
                        onPressed: _contactAdmin,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.lime,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(48, 44),
                          textStyle: AppText.inter(13.5, weight: AppText.bold),
                        ),
                        child: const Text('Lupa akses akun? Hubungi Admin Utama ->'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
