import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/neo_widgets.dart';
import '../../data/models/pengelola.dart';

enum AdminTab { dasbor, literatur, pengelola, profil }

/// Bottom nav pil Studio. Varian [dark] untuk layar gelap (#242428) dan
/// carbon (#181818) untuk layar terang.
class AdminBottomNav extends StatelessWidget {
  const AdminBottomNav({super.key, required this.current, this.onDarkScreen = true});

  final AdminTab current;
  final bool onDarkScreen;

  static const _routes = {
    AdminTab.dasbor: '/admin',
    AdminTab.literatur: '/admin/literatur',
    AdminTab.pengelola: '/admin/pengelola',
    AdminTab.profil: '/admin/profil',
  };

  static const _labels = {
    AdminTab.dasbor: 'Dasbor',
    AdminTab.literatur: 'Literatur',
    AdminTab.pengelola: 'Pengelola',
    AdminTab.profil: 'Profil',
  };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Navigasi Studio',
      child: Container(
        height: 60,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: onDarkScreen ? AppColors.surfaceDark : AppColors.ink,
          borderRadius: BorderRadius.circular(30),
          border: onDarkScreen ? Border.all(color: AppColors.outlineDark) : null,
        ),
        child: Row(
          children: [
            for (final tab in AdminTab.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: tab == current,
                  label: _labels[tab],
                  hint: tab == current ? 'Halaman saat ini' : null,
                  excludeSemantics: true,
                  child: Material(
                    color: tab == current ? AppColors.lime : Colors.transparent,
                    shape: const StadiumBorder(),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: tab == current
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              context.go(_routes[tab]!);
                            },
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              _labels[tab]!,
                              style: AppText.inter(
                                12,
                                weight: tab == current ? AppText.extraBold : AppText.semiBold,
                                color: tab == current ? AppColors.ink : AppColors.zinc200,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kerangka layar Studio: konten bisa digulir + bottom nav tetap.
///
/// Hanya bottom nav yang menempel di bawah. Tombol aksi ([bottom]) ikut
/// digulir di akhir konten, persis di bawah kartu form seperti di desain,
/// supaya ruang baca tidak menyempit (penting saat teks sistem diperbesar).
/// Tepi bawah area gulir diberi gradasi agar konten tampak memudar, bukan
/// terpotong tajam.
class AdminScaffold extends StatelessWidget {
  const AdminScaffold({super.key, required this.children, this.tab, this.dark = true, this.bottom});

  final List<Widget> children;
  final AdminTab? tab;
  final bool dark;

  /// Tombol aksi utama di akhir konten (misalnya "Simpan").
  final Widget? bottom;

  static const _fadeHeight = 28.0;

  @override
  Widget build(BuildContext context) {
    final bg = dark ? AppColors.ink : AppColors.paper;
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, _fadeHeight),
                    children: [
                      ...children,
                      if (bottom != null) ...[const SizedBox(height: 20), bottom!],
                    ],
                  ),
                  if (tab != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: _fadeHeight,
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [bg.withValues(alpha: 0), bg],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (tab != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                child: AdminBottomNav(current: tab!, onDarkScreen: dark),
              ),
          ],
        ),
      ),
    );
  }
}

/// Baris judul layar Studio: tombol kembali + judul dua bagian.
class AdminTitleBar extends StatelessWidget {
  const AdminTitleBar({
    super.key,
    required this.plain,
    required this.script,
    this.scriptColor = AppColors.lime,
    this.onBack,
    this.trailing,
  });

  final String plain;
  final String script;
  final Color scriptColor;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BackCircleButton(
          onPressed: onBack ?? () => context.canPop() ? context.pop() : context.go('/admin'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ScriptTitle(plain: plain, script: script, scriptColor: scriptColor),
        ),
        ?trailing,
      ],
    );
  }
}

/// Judul layar terang ("Kelola Literatur", "Tim Pengelola").
class AdminLightTitle extends StatelessWidget {
  const AdminLightTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: AppText.inter(23, weight: AppText.extraBold, letterSpacing: -0.8),
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Kartu putih berisi formulir.
class FormCard extends StatelessWidget {
  const FormCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(color: AppColors.paper, borderRadius: BorderRadius.circular(26)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

InputDecoration neoInputDecoration({String? hint, Widget? suffix, String? errorText}) {
  OutlineInputBorder border(Color c, double w) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: AppText.inter(14.5, weight: AppText.medium, color: AppColors.textMuted),
    filled: true,
    fillColor: AppColors.zinc100,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    suffixIcon: suffix,
    errorText: errorText,
    errorStyle: AppText.inter(12.5, weight: AppText.bold, color: AppColors.danger),
    errorMaxLines: 3,
    enabledBorder: border(AppColors.ink, 1.5),
    focusedBorder: border(AppColors.orchid, 3),
    errorBorder: border(AppColors.danger, 2),
    focusedErrorBorder: border(AppColors.danger, 3),
    disabledBorder: border(AppColors.zinc300, 1.5),
  );
}

/// Label + kolom isian. Label terhubung ke kolom untuk pembaca layar.
class NeoField extends StatelessWidget {
  const NeoField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.required = false,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.obscure = false,
    this.suffix,
    this.maxLines = 1,
    this.enabled = true,
    this.onSubmitted,
    this.focusNode,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool required;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscure;
  final Widget? suffix;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              required ? '$label *' : label,
              style: AppText.inter(12.5, weight: AppText.extraBold),
            ),
          ),
          const SizedBox(height: 7),
          Semantics(
            label: required ? '$label, wajib diisi' : label,
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              obscureText: obscure,
              maxLines: obscure ? 1 : maxLines,
              minLines: 1,
              keyboardType: keyboardType,
              textInputAction: maxLines > 1 ? TextInputAction.newline : textInputAction,
              autofillHints: autofillHints,
              onFieldSubmitted: onSubmitted,
              style: AppText.inter(15, weight: AppText.semiBold),
              decoration: neoInputDecoration(hint: hint, suffix: suffix),
              validator:
                  validator ??
                  (required
                      ? (v) => (v == null || v.trim().isEmpty) ? '$label wajib diisi.' : null
                      : null),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol "Lihat" / "Sembunyi" di dalam kolom kata sandi.
class RevealButton extends StatelessWidget {
  const RevealButton({super.key, required this.revealed, required this.onPressed});
  final bool revealed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Semantics(
        button: true,
        label: revealed ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
        excludeSemantics: true,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.ink,
            foregroundColor: AppColors.lime,
            minimumSize: const Size(64, 40),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: const StadiumBorder(),
            textStyle: AppText.inter(12, weight: AppText.extraBold),
          ),
          child: Text(revealed ? 'Tutup' : 'Lihat'),
        ),
      ),
    );
  }
}

/// Kolom pilihan bergaya NeoField.
class NeoDropdown<T> extends StatelessWidget {
  const NeoDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.hint = 'Pilih',
    this.required = false,
    this.enabled = true,
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final String hint;
  final bool required;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              required ? '$label *' : label,
              style: AppText.inter(12.5, weight: AppText.extraBold),
            ),
          ),
          const SizedBox(height: 7),
          Semantics(
            label: required ? '$label, wajib dipilih' : label,
            child: DropdownButtonFormField<T>(
              initialValue: value,
              isExpanded: true,
              dropdownColor: AppColors.paper,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.ink),
              style: AppText.inter(15, weight: AppText.semiBold),
              decoration: neoInputDecoration(hint: hint),
              hint: Text(
                hint,
                style: AppText.inter(14.5, weight: AppText.medium, color: AppColors.textMuted),
              ),
              items: [
                for (final item in items)
                  DropdownMenuItem(value: item, child: Text(itemLabel(item))),
              ],
              onChanged: enabled ? onChanged : null,
              validator: required ? (v) => v == null ? '$label wajib dipilih.' : null : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Avatar inisial / foto pengelola.
class PengelolaAvatar extends StatelessWidget {
  const PengelolaAvatar({
    super.key,
    required this.pengelola,
    this.size = 48,
    this.color = AppColors.orchid,
    this.bordered = false,
  });

  final Pengelola pengelola;
  final double size;
  final Color color;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final initials = Center(
      child: Text(pengelola.inisial, style: AppText.inter(size * 0.33, weight: AppText.black)),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: bordered ? Border.all(color: AppColors.ink, width: 1.5) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: NetImage(url: pengelola.avatarUrl, fallback: initials),
      ),
    );
  }
}

/// Warna avatar bergantian agar daftar mudah dibedakan.
Color avatarColorFor(int index) => index.isEven ? AppColors.lime : AppColors.orchid;

String? validateEmail(String? v) {
  final value = v?.trim() ?? '';
  if (value.isEmpty) return 'Surel wajib diisi.';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
    return 'Format surel belum benar, contoh: nama@liditune.id';
  }
  return null;
}

String? validatePassword(String? v) {
  final value = v ?? '';
  if (value.isEmpty) return 'Kata sandi wajib diisi.';
  if (value.length < 8) return 'Kata sandi minimal 8 karakter.';
  return null;
}

String? validatePhone(String? v) {
  final value = (v ?? '').replaceAll(RegExp(r'[\s-]'), '');
  if (value.isEmpty) return 'Nomor HP wajib diisi.';
  if (!RegExp(r'^(\+62|62|0)8[0-9]{7,12}$').hasMatch(value)) {
    return 'Nomor HP belum benar, contoh: 081234567890';
  }
  return null;
}
