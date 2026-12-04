import 'package:flutter/material.dart';
import 'constants.dart';

/// Material 3 theme tuned to the BoxWise brand (strategy §5).
class BoxWiseTheme {
  BoxWiseTheme._();

  static ThemeData light() {
    final scheme = const ColorScheme.light(
      primary: BrandColors.teal,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFCBE6EC),
      onPrimaryContainer: BrandColors.tealDark,
      secondary: BrandColors.amber,
      onSecondary: Color(0xFF3A2A0A),
      secondaryContainer: Color(0xFFFBE3BE),
      onSecondaryContainer: BrandColors.amberDark,
      tertiary: BrandColors.navy,
      onTertiary: Colors.white,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: BrandColors.offWhite,
      onSurface: BrandColors.ink,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFF4EFE4),
      surfaceContainer: Color(0xFFEFE9DC),
      surfaceContainerHigh: Color(0xFFE9E3D4),
      surfaceContainerHighest: Color(0xFFE3DCCB),
      outline: BrandColors.hairline,
      outlineVariant: Color(0xFFCFC9BB),
    );

    return _base(scheme).copyWith(
      scaffoldBackgroundColor: BrandColors.offWhite,
      appBarTheme: const AppBarTheme(
        backgroundColor: BrandColors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = const ColorScheme.dark(
      primary: Color(0xFF7CCBD6),
      onPrimary: Color(0xFF04262E),
      primaryContainer: BrandColors.teal,
      onPrimaryContainer: Color(0xFFBFE9EF),
      secondary: BrandColors.amber,
      onSecondary: Color(0xFF3A2A0A),
      secondaryContainer: BrandColors.amberDark,
      onSecondaryContainer: Colors.white,
      tertiary: Color(0xFFADC7E0),
      surface: Color(0xFF101A20),
      onSurface: Color(0xFFE7EEF0),
      surfaceContainer: Color(0xFF16232A),
    );
    return _base(scheme).copyWith(
      scaffoldBackgroundColor: const Color(0xFF0C1418),
      appBarTheme: const AppBarTheme(
        backgroundColor: BrandColors.tealDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }

  static ThemeData _base(ColorScheme scheme) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      splashFactory: InkSparkle.splashFactory,
    );

    return base.copyWith(
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outline),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.surfaceContainerHigh,
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.42),
          minimumSize: const Size.fromHeight(ButtonHeights.standard),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ButtonShapes.standard),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          backgroundColor: scheme.primaryContainer,
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.42),
          minimumSize: const Size.fromHeight(ButtonHeights.standard),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ButtonShapes.standard),
          ),
          side: BorderSide(color: scheme.outline),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          minimumSize: const Size.fromHeight(ButtonHeights.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ButtonShapes.compact),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurface,
          backgroundColor: Colors.transparent,
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          minimumSize: const Size(
            ButtonHeights.minTouch,
            ButtonHeights.minTouch,
          ),
          iconSize: 22,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ButtonShapes.compact),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        focusElevation: 4,
        hoverElevation: 4,
        disabledElevation: 0,
        highlightElevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ButtonShapes.fab),
        ),
        extendedPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        // Pills are allowed for filters/tags (design system §2).
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ButtonShapes.compact),
        ),
        side: BorderSide(color: scheme.outline),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
      splashFactory: InkSparkle.splashFactory,
      splashColor: scheme.primary.withValues(alpha: 0.10),
      highlightColor: scheme.primary.withValues(alpha: 0.06),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textTheme: base.textTheme.copyWith(
        // Bold, "stamped" weight for box numbers — a core visual element.
        headlineLarge: const TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        headlineMedium: const TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        displaySmall: const TextStyle(
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
        ),
      ),
    );
  }
}
