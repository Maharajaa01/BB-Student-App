import 'package:material_ui/material_ui.dart';

import '../../app/theme/colors.dart';

/// The `style` key every API response carries, in one place.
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

  Color get color => switch (this) {
        StatusStyle.success => BrandColors.success,
        StatusStyle.info => BrandColors.info,
        StatusStyle.warning => BrandColors.warning,
        StatusStyle.danger => BrandColors.danger,
        StatusStyle.muted => BrandColors.muted,
      };
}

/// Foreground and tinted background for a chip of [style].
class StyleColors {
  const StyleColors(this.foreground, this.background, this.accent);

  final Color foreground;
  final Color background;

  /// The full-strength colour (bars, rings, dots).
  final Color accent;

  factory StyleColors.of(StatusStyle style, Brightness brightness) {
    final accent = style.color;
    if (brightness == Brightness.dark) {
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

  factory StyleColors.fromContext(BuildContext context, StatusStyle style) =>
      StyleColors.of(style, Theme.of(context).brightness);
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
