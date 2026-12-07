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
    required this.highlighter,
    required this.onHighlighter,
    required this.inkBand,
    required this.onInkBand,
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

  /// The logo's yellow as a highlighter swipe behind the one figure that
  /// matters most on a screen. Never a fill, never on text alone.
  final Color highlighter;
  final Color onHighlighter;

  /// Ink navy: the uniform-and-fountain-pen colour of large bands (the
  /// evening journey, the profile header).
  final Color inkBand;
  final Color onInkBand;

  bool get isDark => brightness == Brightness.dark;

  // Paper, pure black, company gold (#FFB902), and semantic status hues.
  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFF6F6F7),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFEEEEF1),
    hairline: Color(0xFFE4E4E7),
    textPrimary: Color(0xFF0B0B0B),
    textSecondary: Color(0xFF52525B),
    textTertiary: Color(0xFF8A8A94),
    primary: Color(0xFF0B0B0B),
    onPrimary: Color(0xFFFFFFFF),
    blue: Color(0xFF2C64E0),
    purple: Color(0xFF7448D8),
    green: Color(0xFF168A55),
    orange: Color(0xFFDD6B0B),
    yellow: Color(0xFFD99A00),
    red: Color(0xFFC8102E),
    safety: Color(0xFFBDF3DA),
    safetyDeep: Color(0xFF0E8F6B),
    onSafety: Color(0xFF07382A),
    shadow: Color(0xFF0B0B0B),
    highlighter: Color(0xFFFFB902),
    onHighlighter: Color(0xFF0B0B0B),
    inkBand: Color(0xFF0B0B0B),
    onInkBand: Color(0xFFFFFFFF),
  );

  // Obsidian at night: pure black paper, white ink, #FFB902 gold.
  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF0B0B0B),
    surface: Color(0xFF141416),
    surfaceRaised: Color(0xFF1E1E22),
    surfaceSunken: Color(0xFF101012),
    hairline: Color(0xFF2B2B30),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA1A1AA),
    textTertiary: Color(0xFF71717A),
    primary: Color(0xFFFFB902),
    onPrimary: Color(0xFF0B0B0B),
    blue: Color(0xFF7AA4FF),
    purple: Color(0xFFB79BFF),
    green: Color(0xFF52D29B),
    orange: Color(0xFFFF9E4D),
    yellow: Color(0xFFFFCD45),
    red: Color(0xFFFF5D73),
    safety: Color(0xFF72E5BD),
    safetyDeep: Color(0xFF55B9D9),
    onSafety: Color(0xFF032A20),
    shadow: Color(0xFF000000),
    highlighter: Color(0xFFFFB902),
    onHighlighter: Color(0xFF0B0B0B),
    inkBand: Color(0xFF141416),
    onInkBand: Color(0xFFFFFFFF),
  );

  /// Deep black with a subtle warm #FFB902 gold sheen for hero bands.
  List<Color> get inkGradient => isDark
      ? const [Color(0xFF070708), Color(0xFF151518), Color(0xFF261D06)]
      : const [Color(0xFF050505), Color(0xFF101013), Color(0xFF231A05)];

  /// Solid brand accent fill (Black on paper, #FFB902 on dark).
  Color get royalInk => isDark ? highlighter : inkBand;

  static AppPalette of(Brightness b) => b == Brightness.dark ? dark : light;

  /// Soft fill behind an icon or a chip in [hue].
  Color tint(Color hue) => hue.withValues(alpha: isDark ? 0.16 : 0.11);

  /// [hue] darkened (light) or lightened (dark) for text on a [tint].
  Color ink(Color hue) => isDark ? Color.lerp(hue, Colors.white, 0.18)! : Color.lerp(hue, Colors.black, 0.22)!;
}
