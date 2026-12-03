import 'package:material_ui/material_ui.dart';

abstract final class BrandColors {
  static const black = Color(0xFF0B0B0B);
  static const white = Color(0xFFFFFFFF);

  /// Mint means "safe / reached home / good".
  static const mint = Color(0xFFB8F5D0);
  static const onMint = Color(0xFF0B3D22);

  /// The yellow ring of the academy logo; used only around the logo.
  static const logoYellow = Color(0xFFF5E50F);

  static const success = Color(0xFF16A34A);
  static const info = Color(0xFF2563EB);
  static const warning = Color(0xFFD97706);
  static const danger = Color(0xFFDC2626);
  static const muted = Color(0xFF9CA3AF);

  // Neutrals
  static const surfaceLight = Color(0xFFFFFFFF);
  static const backgroundLight = Color(0xFFF6F6F4);
  static const hairlineLight = Color(0xFFE5E5E2);
  static const textSecondaryLight = Color(0xFF5B5B57);

  static const surfaceDark = Color(0xFF161616);
  static const backgroundDark = Color(0xFF0B0B0B);
  static const hairlineDark = Color(0xFF2A2A2A);
  static const textSecondaryDark = Color(0xFFA3A3A0);
}
