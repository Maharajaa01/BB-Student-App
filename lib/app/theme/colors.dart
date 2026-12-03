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
  static const success = Color(0xFF17975A);
  static const info = Color(0xFF2F6FEB);
  static const warning = Color(0xFFE8710A);
  static const danger = Color(0xFFD93636);
  static const muted = Color(0xFF9CA3AF);

  // Neutrals (AppPalette.light / AppPalette.dark).
  static const surfaceLight = Color(0xFFFFFFFF);
  static const backgroundLight = Color(0xFFF7F6F2);
  static const hairlineLight = Color(0xFFE6E4DE);
  static const textSecondaryLight = Color(0xFF5A6378);

  static const surfaceDark = Color(0xFF121722);
  static const backgroundDark = Color(0xFF0A0D12);
  static const hairlineDark = Color(0xFF242D3D);
  static const textSecondaryDark = Color(0xFFA2ACBA);
}
