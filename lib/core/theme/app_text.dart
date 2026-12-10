import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Gaya teks dari desain. Ukuran memakai satuan logical pixel dan tetap
/// mengikuti pengaturan ukuran teks sistem (tidak dikunci), sesuai WCAG 1.4.4.
abstract final class AppText {
  static const _inter = 'Inter';
  static const _script = 'Kalam';

  static TextStyle inter(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.ink,
    double letterSpacing = 0,
    double? height,
  }) => TextStyle(
    fontFamily: _inter,
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height == null ? null : height / size,
  );

  /// Aksen tulisan tangan ("hari ini?", "Tulisan", "Pengelola", ...).
  static TextStyle script(double size, {Color color = AppColors.orchid}) => TextStyle(
    fontFamily: _script,
    fontSize: size,
    fontWeight: FontWeight.w700,
    color: color,
    height: 1.1,
  );

  static const medium = FontWeight.w500;
  static const semiBold = FontWeight.w600;
  static const bold = FontWeight.w700;
  static const extraBold = FontWeight.w800;
  static const black = FontWeight.w900;
}
