import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/theme/app_palette.dart';
import '../../design/theme/app_tokens.dart';

export '../../design/theme/app_palette.dart';
export '../../design/theme/app_tokens.dart';

/// Extra colours the Material scheme has no slot for.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.palette,
    required this.mint,
    required this.onMint,
    required this.hairline,
    required this.textSecondary,
    required this.cardBackground,
  });

  factory AppColors.from(AppPalette p) => AppColors(
        palette: p,
        mint: p.safety,
        onMint: p.onSafety,
        hairline: p.hairline,
        textSecondary: p.textSecondary,
        cardBackground: p.surface,
      );

  /// All design tokens for the current brightness.
  final AppPalette palette;

  /// The safety accent (Reached Home, "all good").
  final Color mint;
  final Color onMint;
  final Color hairline;
  final Color textSecondary;
  final Color cardBackground;

  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>()!;

  @override
  AppColors copyWith({
    AppPalette? palette,
    Color? mint,
    Color? onMint,
    Color? hairline,
    Color? textSecondary,
    Color? cardBackground,
  }) =>
      AppColors(
        palette: palette ?? this.palette,
        mint: mint ?? this.mint,
        onMint: onMint ?? this.onMint,
        hairline: hairline ?? this.hairline,
        textSecondary: textSecondary ?? this.textSecondary,
        cardBackground: cardBackground ?? this.cardBackground,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      palette: t < 0.5 ? palette : other.palette,
      mint: Color.lerp(mint, other.mint, t)!,
      onMint: Color.lerp(onMint, other.onMint, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData light() => _build(AppPalette.light);
  static ThemeData dark() => _build(AppPalette.dark);

  static ThemeData _build(AppPalette p) {
    final dark = p.isDark;
    final onSurface = p.textPrimary;

    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.tint(p.primary),
      onPrimaryContainer: p.ink(p.primary),
      secondary: p.safetyDeep,
      onSecondary: Colors.white,
      secondaryContainer: p.tint(p.safetyDeep),
      onSecondaryContainer: p.ink(p.safetyDeep),
      tertiary: p.purple,
      onTertiary: Colors.white,
      error: p.red,
      onError: Colors.white,
      surface: p.surface,
      onSurface: onSurface,
      onSurfaceVariant: p.textSecondary,
      surfaceContainerLowest: p.background,
      surfaceContainerLow: p.background,
      surfaceContainer: p.surface,
      surfaceContainerHigh: dark ? p.surfaceRaised : p.surfaceSunken,
      surfaceContainerHighest: dark ? const Color(0xFF25252A) : const Color(0xFFE4E4E7),
      outline: p.hairline,
      outlineVariant: p.hairline,
      shadow: p.shadow,
      scrim: Colors.black,
      inverseSurface: p.textPrimary,
      onInverseSurface: dark ? p.background : Colors.white,
      inversePrimary: p.isDark ? AppPalette.light.primary : AppPalette.dark.primary,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      fontFamily: Fonts.body,
    );

    final text = base.textTheme.apply(bodyColor: onSurface, displayColor: onSurface);
    // A 1.25 scale (12.5 / 14 / 16 / 20 / 25 / 31). Headings and figures use
    // the condensed cut, which reads as print rather than a web UI; Tamil
    // needs the slightly open 1.45 leading on body text.
    TextStyle? display(TextStyle? t, double size, {double height = 1.08, FontWeight weight = FontWeight.w700}) =>
        t?.copyWith(fontFamily: Fonts.display, fontWeight: weight, fontSize: size, height: height, letterSpacing: 0);
    final textTheme = text.copyWith(
      displayLarge: display(text.displayLarge, 48, height: 1.0),
      displayMedium: display(text.displayMedium, 39, height: 1.0),
      displaySmall: display(text.displaySmall, 31, height: 1.04),
      headlineLarge: display(text.headlineLarge, 31),
      headlineMedium: display(text.headlineMedium, 31),
      headlineSmall: display(text.headlineSmall, 25),
      titleLarge: display(text.titleLarge, 22, height: 1.15),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 16.5, height: 1.3),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 14.5, height: 1.3),
      bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 14.5, height: 1.45, color: onSurface),
      bodySmall: text.bodySmall?.copyWith(fontSize: 13, height: 1.4, color: p.textSecondary),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 15.5),
      labelMedium: text.labelMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
      labelSmall: text.labelSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 12),
    );

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.md),
      side: BorderSide(color: p.hairline),
    );
    final fieldRadius = BorderRadius.circular(Radii.md);

    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      textTheme: textTheme,
      extensions: [AppColors.from(p)],
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: cardShape,
      ),
      dividerTheme: DividerThemeData(color: p.hairline, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.tint(p.primary),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill)),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected) ? p.ink(p.primary) : p.textSecondary,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? p.ink(p.primary) : p.textSecondary,
          ),
        ),
      ),
      // Same ink as the bottom bar's selected pill, so wide screens match phones.
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: p.surface,
        indicatorColor: p.royalInk,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill)),
        selectedIconTheme: IconThemeData(color: dark ? p.onHighlighter : p.highlighter),
        unselectedIconTheme: IconThemeData(color: p.textSecondary),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: dark ? p.highlighter : p.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(color: p.textSecondary),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: p.textPrimary.withValues(alpha: 0.08),
          disabledForegroundColor: p.textPrimary.withValues(alpha: 0.38),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, Spacing.minTouch),
          foregroundColor: onSurface,
          side: BorderSide(color: p.hairline),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, Spacing.minTouch),
          foregroundColor: p.ink(p.primary),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.highlighter,
        selectionColor: p.highlighter.withValues(alpha: 0.25),
        selectionHandleColor: p.highlighter,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? p.surfaceRaised : p.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: p.hairline)),
        enabledBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: p.hairline)),
        focusedBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: p.highlighter, width: 2.0)),
        errorBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: p.red)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: p.red, width: 1.8)),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: p.hairline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.pill)),
        labelStyle: textTheme.labelMedium,
        backgroundColor: p.surface,
        selectedColor: p.tint(p.primary),
        secondarySelectedColor: p.tint(p.primary),
        showCheckmark: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? p.surfaceRaised : p.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: dark ? p.textPrimary : Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm + 4)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? p.surfaceRaised : p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.hairline,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark ? p.surfaceRaised : p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.lg)),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 56,
        iconColor: p.textSecondary,
        titleTextStyle: textTheme.bodyLarge,
        subtitleTextStyle: textTheme.bodySmall,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.highlighter, linearTrackColor: p.hairline),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: p.highlighter.withValues(alpha: dark ? 0.22 : 0.24),
          selectedForegroundColor: dark ? p.highlighter : p.textPrimary,
          side: BorderSide(color: p.hairline),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.highlighter : null,
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onHighlighter : null,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
