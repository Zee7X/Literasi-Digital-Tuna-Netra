import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../../data/demo/demo_backend.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Mengisi tinggi layar, tetapi berubah menjadi bisa digulir jika isi tidak
/// muat (misalnya ukuran teks sistem diperbesar 200%).
class FillOrScroll extends StatelessWidget {
  const FillOrScroll({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 20),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(0, constraints.maxHeight - padding.vertical),
          ),
          child: IntrinsicHeight(child: child),
        ),
      ),
    );
  }
}

/// Judul dua bagian: teks Inter tebal + aksen tulisan tangan miring.
/// Pembaca layar mendengar satu judul utuh, misalnya "Pindai Tulisan".
class ScriptTitle extends StatelessWidget {
  const ScriptTitle({
    super.key,
    required this.plain,
    required this.script,
    this.size = 22,
    this.plainColor = AppColors.paper,
    this.scriptColor = AppColors.lime,
    this.tilt = -0.05,
  });

  final String plain;
  final String script;
  final double size;
  final Color plainColor;
  final Color scriptColor;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: '$plain $script',
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(
            plain,
            style: AppText.inter(
              size,
              weight: AppText.extraBold,
              color: plainColor,
              letterSpacing: size >= 28 ? -1.0 : -0.5,
            ),
          ),
          Transform.rotate(
            angle: tilt,
            child: Text(script, style: AppText.script(size + 1, color: scriptColor)),
          ),
        ],
      ),
    );
  }
}

/// Zona sentuh besar dengan sudut membulat (kartu beranda, tombol utama).
///
/// Seluruh isi digabung menjadi satu elemen pembaca layar dengan
/// [label] dan [hint] yang jelas.
class TapZone extends StatelessWidget {
  const TapZone({
    super.key,
    required this.label,
    required this.onTap,
    required this.child,
    this.hint,
    this.color = AppColors.lime,
    this.radius = 28,
    this.border,
    this.onLongPress,
    this.customActions,
    this.value,
    this.liveRegion = false,
  });

  final String label;
  final String? hint;
  final String? value;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget child;
  final Color color;
  final double radius;
  final BorderSide? border;
  final Map<CustomSemanticsAction, VoidCallback>? customActions;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border ?? BorderSide.none,
    );
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      label: label,
      hint: hint,
      value: value,
      liveRegion: liveRegion,
      customSemanticsActions: customActions,
      onTap: onTap,
      onLongPress: onLongPress,
      excludeSemantics: true,
      child: Material(
        color: color,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          onLongPress: onLongPress,
          splashColor: AppColors.ink.withValues(alpha: 0.12),
          highlightColor: AppColors.ink.withValues(alpha: 0.06),
          child: child,
        ),
      ),
    );
  }
}

/// Tombol pil penuh (misalnya "Masuk ke Panel", "Simpan Literatur").
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.lime,
    this.textColor = AppColors.ink,
    this.border,
    this.height = 58,
    this.fontSize = 16,
    this.loading = false,
    this.semanticsHint,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;
  final BorderSide? border;
  final double height;
  final double fontSize;
  final bool loading;
  final String? semanticsHint;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      hint: semanticsHint,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: FilledButton(
          onPressed: loading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: textColor,
            disabledBackgroundColor: color.withValues(alpha: 0.6),
            disabledForegroundColor: textColor,
            minimumSize: Size.fromHeight(height),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: StadiumBorder(side: border ?? BorderSide.none),
            textStyle: AppText.inter(fontSize, weight: AppText.extraBold),
          ),
          child: loading
              ? Semantics(
                  label: 'Memproses',
                  child: SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 3, color: textColor),
                  ),
                )
              : Text(label, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

/// Tombol kotak kecil (Edit, Hapus, QR) - minimal 44dp sesuai spec panel.
class ActionChipButton extends StatelessWidget {
  const ActionChipButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.color,
    this.textColor = AppColors.paper,
    this.semanticLabel,
  });

  final String label;
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      excludeSemantics: semanticLabel != null,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: AppText.inter(13, weight: AppText.extraBold),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// Tombol bulat "kembali" 44dp di kiri atas layar Studio.
class BackCircleButton extends StatelessWidget {
  const BackCircleButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Kembali',
      excludeSemantics: true,
      child: Material(
        color: AppColors.surfaceDark2,
        shape: const CircleBorder(side: BorderSide(color: AppColors.outlineMuted)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: const SizedBox.square(
            dimension: 48,
            child: Icon(Icons.chevron_left_rounded, color: AppColors.paper, size: 30),
          ),
        ),
      ),
    );
  }
}

/// Label kecil kapital di dalam pil ("MEMUAT AUDIO", "SAMPUL").
class TagPill extends StatelessWidget {
  const TagPill(
    this.text, {
    super.key,
    this.color = AppColors.ink,
    this.textColor = AppColors.lime,
    this.border,
  });

  final String text;
  final Color color;
  final Color textColor;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: border == null ? null : Border.all(color: border!, width: 1.5),
      ),
      child: Text(
        text,
        style: AppText.inter(10.5, weight: AppText.extraBold, color: textColor),
      ),
    );
  }
}

/// Stiker miring dekoratif (tidak dibacakan pembaca layar).
class Sticker extends StatelessWidget {
  const Sticker({
    super.key,
    required this.child,
    this.angle = -0.08,
    this.color = AppColors.orchid,
    this.radius = 8,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    this.borderWidth = 1.5,
  });

  final Widget child;
  final double angle;
  final Color color;
  final double radius;
  final EdgeInsets padding;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: angle,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: AppColors.ink, width: borderWidth),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Ilustrasi halftone dari desain (dekoratif).
class Illustration extends StatelessWidget {
  const Illustration(this.name, {super.key, this.width, this.height});
  final String name;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset(
        'assets/illustrations/$name.png',
        width: width,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// Lingkaran ikon hitam 68dp pada kartu beranda.
class IconDisc extends StatelessWidget {
  const IconDisc({super.key, required this.child, this.size = 68});
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: AppColors.ink, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

/// Gambar jaringan / berkas demo dengan fallback.
class NetImage extends StatelessWidget {
  const NetImage({super.key, required this.url, required this.fallback, this.fit = BoxFit.cover});

  final String? url;
  final Widget fallback;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return fallback;
    final bytes = DemoBlobs.instance.get(u);
    if (bytes != null) {
      return Image.memory(bytes, fit: fit, errorBuilder: (_, _, _) => fallback);
    }
    return Image.network(u, fit: fit, errorBuilder: (_, _, _) => fallback);
  }
}

/// Jarak vertikal standar.
const gap8 = SizedBox(height: 8);
const gap12 = SizedBox(height: 12);
const gap16 = SizedBox(height: 16);
const gap20 = SizedBox(height: 20);

void showNeoSnack(BuildContext context, String message, {bool error = false}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger?.hideCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(
      backgroundColor: error ? AppColors.danger : AppColors.lime,
      content: Text(
        message,
        style: AppText.inter(
          15,
          weight: AppText.extraBold,
          color: error ? AppColors.paper : AppColors.ink,
        ),
      ),
    ),
  );
}

/// Dialog konfirmasi untuk aksi yang tidak bisa dibatalkan.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(title),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.ink,
            minimumSize: const Size(88, 48),
            textStyle: AppText.inter(15, weight: AppText.extraBold),
          ),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: destructive ? AppColors.danger : AppColors.ink,
            foregroundColor: destructive ? AppColors.paper : AppColors.lime,
            minimumSize: const Size(88, 48),
            textStyle: AppText.inter(15, weight: AppText.extraBold),
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
