import 'package:flutter/painting.dart';

/// Palet "Inter Neo-Pop" dari desain FigCraft `liditune-redesign.figcraft`.
///
/// Kontras utama (WCAG): carbon di atas lime 15.51:1 (AAA),
/// carbon di atas orchid 6.15:1 (AA).
abstract final class AppColors {
  static const orchid = Color(0xFFC575F8); // Electric Orchid
  static const lime = Color(0xFFD8FF54); // Acid Lime
  static const ink = Color(0xFF181818); // Ink Carbon
  static const paper = Color(0xFFFFFFFF); // Paper White

  // Netral pendukung (zinc).
  static const island = Color(0xFF09090B);
  static const viewfinder = Color(0xFF0F0F12);
  static const surfaceDark = Color(0xFF242428);
  static const surfaceDark2 = Color(0xFF27272A);
  static const outlineDark = Color(0xFF3F3F46);
  static const outlineMuted = Color(0xFF52525B);
  static const zinc100 = Color(0xFFF4F4F5);
  static const zinc200 = Color(0xFFE4E4E7);
  static const zinc300 = Color(0xFFD4D4D8);
  static const zinc400 = Color(0xFFA1A1AA);
  static const textMuted = Color(0xFF52525B);
  static const textMuted2 = Color(0xFF3F3F46);
  static const readingCard = Color(0xFFF8F8F7);

  // Aksi CMS (minimal 44dp sesuai spec panel).
  static const success = Color(0xFF15803D);
  static const danger = Color(0xFFB91C1C);
  static const secureDot = Color(0xFF7E22CE);
}
