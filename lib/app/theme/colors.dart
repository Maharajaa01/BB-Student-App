import 'package:material_ui/material_ui.dart';

/// Fixed brand colours. Anything that should follow light / dark comes from
/// `AppPalette` (via `context.palette`) instead.
abstract final class BrandColors {
  static const black = Color(0xFF0B0B0B);
  static const white = Color(0xFFFFFFFF);

  /// Mint means "safe / reached home / good".
  static const mint = Color(0xFFB8F5D0);
  static const onMint = Color(0xFF0B3D22);

  /// The yellow ring of the academy logo; used only around the logo.
  static const logoYellow = Color(0xFFF5E50F);

  // Status colours: the light palette's hues (AppPalette.light).
  static const success = Color(0xFF168A55);
  static const info = Color(0xFF2C64E0);
  static const warning = Color(0xFFDD6B0B);
  static const danger = Color(0xFFC8102E);
  static const muted = Color(0xFF9CA3AF);

  // Neutrals (AppPalette.light / AppPalette.dark).
  static const surfaceLight = Color(0xFFFFFFFF);
  static const backgroundLight = Color(0xFFF5F6F8);
  static const hairlineLight = Color(0xFFE0E3EA);
  static const textSecondaryLight = Color(0xFF545E73);

  static const surfaceDark = Color(0xFF121A2E);
  static const backgroundDark = Color(0xFF0B1020);
  static const hairlineDark = Color(0xFF253049);
  static const textSecondaryDark = Color(0xFFA5AEC2);
}
