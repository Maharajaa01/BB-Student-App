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

  // Paper, ink navy, the logo's yellow as a highlighter, and teacher's red
  // for the few things that are really wrong.
  static const light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFF5F6F8),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    surfaceSunken: Color(0xFFECEEF2),
    hairline: Color(0xFFE0E3EA),
    textPrimary: Color(0xFF16213E),
    textSecondary: Color(0xFF545E73),
    textTertiary: Color(0xFF8790A2),
    primary: Color(0xFF16213E),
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
    shadow: Color(0xFF16213E),
    highlighter: Color(0xFFF5E50F),
    onHighlighter: Color(0xFF16213E),
    inkBand: Color(0xFF16213E),
    onInkBand: Color(0xFFFFFFFF),
  );

  // Ink at night: navy-black paper, pale ink.
  static const dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF0B1020),
    surface: Color(0xFF121A2E),
    surfaceRaised: Color(0xFF19233C),
    surfaceSunken: Color(0xFF0E1426),
    hairline: Color(0xFF253049),
    textPrimary: Color(0xFFF2F4FA),
    textSecondary: Color(0xFFA5AEC2),
    textTertiary: Color(0xFF6F7990),
    primary: Color(0xFFDCE3F7),
    onPrimary: Color(0xFF0B1020),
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
    highlighter: Color(0xFFF5E50F),
    onHighlighter: Color(0xFF16213E),
    inkBand: Color(0xFF1A2647),
    onInkBand: Color(0xFFFFFFFF),
  );

  /// Fountain-pen ink: navy where the nib starts, royal blue as it spreads,
  /// a brighter blue where it pools. A shade deeper at night. The Home hero
  /// and the selected tab are written in it.
  List<Color> get inkGradient => isDark
      ? const [Color(0xFF0F1850), Color(0xFF1C3398), Color(0xFF2B49C0)]
      : const [Color(0xFF15206A), Color(0xFF2747C8), Color(0xFF3E63E6)];

  /// The royal blue at the heart of [inkGradient], for solid ink fills.
  Color get royalInk => inkGradient[1];

  static AppPalette of(Brightness b) => b == Brightness.dark ? dark : light;

  /// Soft fill behind an icon or a chip in [hue].
  Color tint(Color hue) => hue.withValues(alpha: isDark ? 0.16 : 0.11);

  /// [hue] darkened (light) or lightened (dark) for text on a [tint].
  Color ink(Color hue) => isDark ? Color.lerp(hue, Colors.white, 0.18)! : Color.lerp(hue, Colors.black, 0.22)!;
}
