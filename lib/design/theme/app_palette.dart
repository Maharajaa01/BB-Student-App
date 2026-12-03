import 'package:material_ui/material_ui.dart';

/// Every colour the app paints with, for one brightness.
///
/// Neutrals carry the layout; the five hues each mean one thing:
///   blue    trust, general academic information (attendance)
///   purple  learning and tests
///   green   success, positive performance
///   orange  energy, highlights, money (fees)
///   red     genuine warnings only
/// Mint/teal is the safety colour and belongs to Reached Home.
///
/// The management's grade colours live in `core/grade/grade.dart` and are
/// never recoloured here.
@immutable
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.primary,
    required this.onPrimary,
    required this.blue,
    required this.purple,
    required this.green,
    required this.orange,
    required this.yellow,
    required this.red,
    required this.safety,
    required this.safetyDeep,
    required this.onSafety,
    required this.shadow,
  });

  final Brightness brightness;

  // Neutrals, back to front.
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceSunken;
  final Color hairline;

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  /// Buttons, selection, links.
  final Color primary;
  final Color onPrimary;

  // Hues, tuned per brightness for contrast on [surface].
  final Color blue;
  final Color purple;
  final Color green;
  final Color orange;
  final Color yellow;
  final Color red;

  /// Reached Home.
  final Color safety;
  final Color safetyDeep;
  final Color onSafety;

  final Color shadow;

  bool get isDark => brightness == Brightness.dark;

  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFF7F6F2),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFF0EFEA),
    hairline: Color(0xFFE6E4DE),
    textPrimary: Color(0xFF0F1B3D),
    textSecondary: Color(0xFF5A6378),
    textTertiary: Color(0xFF8A92A3),
    primary: Color(0xFF2F55E4),
    onPrimary: Color(0xFFFFFFFF),
    blue: Color(0xFF2F6FEB),
    purple: Color(0xFF7A4CE0),
    green: Color(0xFF17975A),
    orange: Color(0xFFE8710A),
    yellow: Color(0xFFE0A100),
    red: Color(0xFFD93636),
    safety: Color(0xFFBDF3DA),
    safetyDeep: Color(0xFF0E8F6B),
    onSafety: Color(0xFF07382A),
    shadow: Color(0xFF1B2547),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF0A0D12),
    surface: Color(0xFF121722),
    surfaceRaised: Color(0xFF1A2230),
    surfaceSunken: Color(0xFF0E121A),
    hairline: Color(0xFF242D3D),
    textPrimary: Color(0xFFF5F7FA),
    textSecondary: Color(0xFFA2ACBA),
    textTertiary: Color(0xFF6E7888),
    primary: Color(0xFF8EA6FF),
    onPrimary: Color(0xFF0A0F24),
    blue: Color(0xFF6FA0FF),
    purple: Color(0xFFB496FF),
    green: Color(0xFF4FD39A),
    orange: Color(0xFFFF9F4A),
    yellow: Color(0xFFFFCF4D),
    red: Color(0xFFFF6B6B),
    safety: Color(0xFF72E5BD),
    safetyDeep: Color(0xFF55B9D9),
    onSafety: Color(0xFF032A20),
    shadow: Color(0xFF000000),
  );

  static AppPalette of(Brightness b) => b == Brightness.dark ? dark : light;

  /// Soft fill behind an icon or a chip in [hue].
  Color tint(Color hue) => hue.withValues(alpha: isDark ? 0.16 : 0.11);

  /// [hue] darkened (light) or lightened (dark) for text on a [tint].
  Color ink(Color hue) => isDark ? Color.lerp(hue, Colors.white, 0.18)! : Color.lerp(hue, Colors.black, 0.22)!;
}
