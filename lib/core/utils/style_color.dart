import 'package:material_ui/material_ui.dart';

import '../../design/theme/app_palette.dart';
import '../widgets/context_ext.dart';

/// The `style` key every API response carries, in one place.
///
/// Colours come from [AppPalette], so every chip, dot and bar follows the
/// Light / Dark / System theme. Management grade colours
/// (`core/grade/grade.dart`) are separate and never recoloured here.
enum StatusStyle {
  success,
  info,
  warning,
  danger,
  muted;

  static StatusStyle parse(String? key) => switch (key?.trim().toLowerCase()) {
        'success' || 'green' || 'good' => StatusStyle.success,
        'info' || 'blue' => StatusStyle.info,
        'warning' || 'amber' || 'orange' => StatusStyle.warning,
        'danger' || 'red' || 'error' => StatusStyle.danger,
        _ => StatusStyle.muted,
      };

  /// This style's hue in [p].
  Color hueIn(AppPalette p) => switch (this) {
        StatusStyle.success => p.green,
        StatusStyle.info => p.blue,
        StatusStyle.warning => p.orange,
        StatusStyle.danger => p.red,
        StatusStyle.muted => p.textTertiary,
      };

  /// This style's hue for the theme in force at [context].
  Color resolve(BuildContext context) => hueIn(context.palette);

  /// The hue in the light palette, for code with no [BuildContext].
  /// Widgets should prefer [resolve] so dark mode gets its own tuned hue.
  Color get color => hueIn(AppPalette.light);
}

/// Foreground and tinted background for a chip of [style].
class StyleColors {
  const StyleColors(this.foreground, this.background, this.accent);

  final Color foreground;
  final Color background;

  /// The full-strength colour (bars, rings, dots).
  final Color accent;

  /// Colours for [style] in palette [p]: text darkened (light) or lightened
  /// (dark) for contrast, on a soft tint of the same hue.
  factory StyleColors.ofPalette(StatusStyle style, AppPalette p) {
    final accent = style.hueIn(p);
    if (p.isDark) {
      return StyleColors(
        Color.lerp(accent, Colors.white, 0.45)!,
        accent.withValues(alpha: 0.22),
        accent,
      );
    }
    return StyleColors(
      Color.lerp(accent, Colors.black, 0.45)!,
      accent.withValues(alpha: 0.12),
      accent,
    );
  }

  factory StyleColors.of(StatusStyle style, Brightness brightness) =>
      StyleColors.ofPalette(style, AppPalette.of(brightness));

  factory StyleColors.fromContext(BuildContext context, StatusStyle style) =>
      StyleColors.ofPalette(style, context.palette);
}

/// Attendance band keys -> style.
StatusStyle bandStyle(String? key) => switch (key) {
      'excellent' || 'good' => StatusStyle.success,
      'fair' => StatusStyle.warning,
      'poor' => StatusStyle.danger,
      _ => StatusStyle.muted,
    };

/// Behaviour rating keys -> style.
StatusStyle ratingStyle(String? key) => switch (key) {
      'excellent' || 'good' => StatusStyle.success,
      'attention' => StatusStyle.warning,
      _ => StatusStyle.muted,
    };

/// Fee month status -> style.
StatusStyle feeStatusStyle(String? status) => switch (status) {
      'Paid' || 'Covered by starting payment' || 'No fee' => StatusStyle.success,
      'Partially paid' || 'Due today' => StatusStyle.warning,
      'Overdue' => StatusStyle.danger,
      'Upcoming' || 'Refunded' => StatusStyle.muted,
      _ => StatusStyle.muted,
    };

/// Test result -> style, for when the server leaves `style` out.
StatusStyle testResultStyle(String? result) => switch (result) {
      'Full Mark' => StatusStyle.success,
      'Pass Mark' => StatusStyle.info,
      'Fail' => StatusStyle.danger,
      _ => StatusStyle.muted,
    };
