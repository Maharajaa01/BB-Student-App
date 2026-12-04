import 'package:material_ui/material_ui.dart';

/// Spacing on the 4-point scale.
abstract final class Spacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const screen = 16.0;

  /// Card corners (kept for older call sites; prefer [Radii]).
  static const radius = 16.0;
  static const minTouch = 48.0;

  /// Content never grows wider than this on tablets and the web.
  static const maxContentWidth = 640.0;
}

/// Corners say how important a surface is: the one hero band is the
/// roundest, content panels are quieter, chips and fields tighter still.
abstract final class Radii {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 20.0;

  /// The single hero band of a screen (evening journey, profile header).
  static const hero = 28.0;

  /// Ordinary content panels.
  static const card = 16.0;
  static const pill = 100.0;
}

abstract final class Fonts {
  /// Anek Tamil: one family for English and Tamil, so both scripts match.
  static const body = 'AnekTamil';

  /// The condensed cut: headings and figures.
  static const display = 'AnekTamilCondensed';
}

/// Durations and curves. Short enough to never be in the way.
abstract final class Motion {
  static const fast = Duration(milliseconds: 120);
  static const normal = Duration(milliseconds: 220);
  static const slow = Duration(milliseconds: 360);

  /// Data (rings, bars, counters) filling in.
  static const reveal = Duration(milliseconds: 700);

  /// Delay between items of a staggered entrance.
  static const stagger = Duration(milliseconds: 55);

  static const standard = Curves.easeOutCubic;
  static const emphasized = Curves.easeOutQuart;
  static const spring = Curves.easeOutBack;

  /// False when the phone asks for reduced motion.
  static bool enabled(BuildContext context) => !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  /// [d], or zero when motion is reduced.
  static Duration of(BuildContext context, Duration d) => enabled(context) ? d : Duration.zero;
}
