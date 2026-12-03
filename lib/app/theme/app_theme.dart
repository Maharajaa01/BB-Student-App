import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';

abstract final class Spacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const screen = 16.0;
  static const radius = 16.0;
  static const minTouch = 48.0;
}

abstract final class Fonts {
  static const body = 'Inter';
  static const display = 'SpaceGrotesk';
}

/// Extra colours the Material scheme has no slot for.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.mint,
    required this.onMint,
    required this.hairline,
    required this.textSecondary,
    required this.cardBackground,
  });

  final Color mint;
  final Color onMint;
  final Color hairline;
  final Color textSecondary;
  final Color cardBackground;

  static AppColors of(BuildContext context) => Theme.of(context).extension<AppColors>()!;

  @override
  AppColors copyWith({
    Color? mint,
    Color? onMint,
    Color? hairline,
    Color? textSecondary,
    Color? cardBackground,
  }) =>
      AppColors(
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
      mint: Color.lerp(mint, other.mint, t)!,
      onMint: Color.lerp(onMint, other.onMint, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final background = dark ? BrandColors.backgroundDark : BrandColors.backgroundLight;
    final surface = dark ? BrandColors.surfaceDark : BrandColors.surfaceLight;
    final onSurface = dark ? const Color(0xFFF2F2F0) : BrandColors.black;
    final hairline = dark ? BrandColors.hairlineDark : BrandColors.hairlineLight;
    final secondaryText = dark ? BrandColors.textSecondaryDark : BrandColors.textSecondaryLight;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: dark ? BrandColors.white : BrandColors.black,
      onPrimary: dark ? BrandColors.black : BrandColors.white,
      primaryContainer: BrandColors.mint,
      onPrimaryContainer: BrandColors.onMint,
      secondary: BrandColors.mint,
      onSecondary: BrandColors.onMint,
      secondaryContainer: dark ? const Color(0xFF1F3A2B) : BrandColors.mint,
      onSecondaryContainer: dark ? BrandColors.mint : BrandColors.onMint,
      tertiary: BrandColors.info,
      onTertiary: BrandColors.white,
      error: BrandColors.danger,
      onError: BrandColors.white,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: secondaryText,
      surfaceContainerLowest: background,
      surfaceContainerLow: background,
      surfaceContainer: surface,
      surfaceContainerHigh: dark ? const Color(0xFF1E1E1E) : const Color(0xFFF0F0EE),
      surfaceContainerHighest: dark ? const Color(0xFF262626) : const Color(0xFFE9E9E6),
      outline: hairline,
      outlineVariant: hairline,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: dark ? BrandColors.white : BrandColors.black,
      onInverseSurface: dark ? BrandColors.black : BrandColors.white,
      inversePrimary: BrandColors.mint,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: Fonts.body,
    );

    final text = base.textTheme.apply(bodyColor: onSurface, displayColor: onSurface);
    final textTheme = text.copyWith(
      displayLarge: text.displayLarge?.copyWith(fontFamily: Fonts.display, fontWeight: FontWeight.w700),
      displayMedium:
          text.displayMedium?.copyWith(fontFamily: Fonts.display, fontWeight: FontWeight.w700),
      displaySmall: text.displaySmall?.copyWith(
          fontFamily: Fonts.display, fontWeight: FontWeight.w700, fontSize: 32, height: 1.1),
      headlineLarge: text.headlineLarge?.copyWith(fontFamily: Fonts.display, fontWeight: FontWeight.w700),
      headlineMedium: text.headlineMedium?.copyWith(
          fontFamily: Fonts.display, fontWeight: FontWeight.w700, fontSize: 28, height: 1.15),
      headlineSmall: text.headlineSmall?.copyWith(
          fontFamily: Fonts.display, fontWeight: FontWeight.w700, fontSize: 22),
      titleLarge: text.titleLarge?.copyWith(
          fontFamily: Fonts.display, fontWeight: FontWeight.w700, fontSize: 20),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 16),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
      bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, height: 1.4),
      bodyMedium: text.bodyMedium?.copyWith(fontSize: 14, height: 1.4, color: onSurface),
      bodySmall: text.bodySmall?.copyWith(fontSize: 12.5, height: 1.35, color: secondaryText),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w600, fontSize: 15),
      labelMedium: text.labelMedium?.copyWith(fontWeight: FontWeight.w600, fontSize: 12.5),
      labelSmall: text.labelSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 11.5),
    );

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Spacing.radius),
      side: BorderSide(color: hairline),
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      extensions: [
        AppColors(
          mint: BrandColors.mint,
          onMint: BrandColors.onMint,
          hairline: hairline,
          textSecondary: secondaryText,
          cardBackground: surface,
        ),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        systemOverlayStyle: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: cardShape,
      ),
      dividerTheme: DividerThemeData(color: hairline, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: BrandColors.mint,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? BrandColors.onMint : secondaryText,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.primary.withValues(alpha: 0.25),
          disabledForegroundColor: scheme.onPrimary.withValues(alpha: 0.8),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, Spacing.minTouch),
          foregroundColor: onSurface,
          side: BorderSide(color: hairline),
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, Spacing.minTouch),
          foregroundColor: onSurface,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: onSurface, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: BrandColors.danger),
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: hairline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        labelStyle: textTheme.labelMedium,
        backgroundColor: surface,
        selectedColor: BrandColors.mint,
        secondarySelectedColor: BrandColors.mint,
        showCheckmark: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF2A2A2A) : BrandColors.black,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: 56,
        iconColor: secondaryText,
        titleTextStyle: textTheme.bodyLarge,
        subtitleTextStyle: textTheme.bodySmall,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: onSurface,
        linearTrackColor: hairline,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: BrandColors.mint,
          selectedForegroundColor: BrandColors.onMint,
          side: BorderSide(color: hairline),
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
