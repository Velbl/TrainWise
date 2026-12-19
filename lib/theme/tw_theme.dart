import 'package:flutter/material.dart';

/// Semantic colors, shared with FinWise. Each color has one meaning
/// (see DESIGN_SYSTEM.md). Pages never use literal colors.
class TwColors {
  TwColors._();

  static const bg = Color(0xFF14161F);
  static const surface = Color(0xFF1E2432);
  static const surfaceHigh = Color(0xFF2A3142);
  static const outline = Color(0xFF3A3F50);

  /// Actions, selected, done.
  static const accent = Color(0xFF4ECDC4);

  /// Personal record, goal reached.
  static const positive = Color(0xFF2ECC71);

  /// Errors, delete.
  static const negative = Color(0xFFFF6B6B);

  /// Warnings, sync pending too long.
  static const warning = Color(0xFFFFB84D);
  static const body = Color(0xFF4A9FFF);
  static const strength = Color(0xFFB084CC);
  static const food = Color(0xFFFF8C42);

  /// Text on a tinted [strength] background.
  static const strengthText = Color(0xFFD9BDEB);

  /// Marks for Strength, Hypertrophy and Endurance, always with a label.
  /// Checked for contrast on [surface] and for color blindness.
  static const typeShades = [Color(0xFF8A5FB0), strength, Color(0xFFE3CFF2)];

  static const text = Colors.white;
  static const textMuted = Color(0xFF9CA3AF);
  static const textDisabled = Color(0xFF6B7280);
}

/// 8 small (chips, inputs), 12 buttons and cards, 20 sheets and dialogs.
class TwRadius {
  TwRadius._();
  static const small = 8.0;
  static const medium = 12.0;
  static const large = 20.0;
}

class TwSpace {
  TwSpace._();
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 16.0;
  static const l = 24.0;
  static const xl = 32.0;
}

/// The only text sizes in the app: 12, 13, 15, 18, 24, 32.
const _textTheme = TextTheme(
  displaySmall: TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
  headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
  titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
  titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
  bodyLarge: TextStyle(fontSize: 15),
  bodyMedium: TextStyle(fontSize: 15),
  bodySmall: TextStyle(fontSize: 13, color: TwColors.textMuted),
  labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
  labelMedium: TextStyle(fontSize: 13),
  labelSmall: TextStyle(fontSize: 12),
);

ThemeData buildTwTheme() {
  const scheme = ColorScheme.dark(
    primary: TwColors.accent,
    onPrimary: TwColors.bg,
    secondary: TwColors.accent,
    onSecondary: TwColors.bg,
    surface: TwColors.surface,
    onSurface: TwColors.text,
    error: TwColors.negative,
    onError: TwColors.bg,
    outline: TwColors.outline,
    outlineVariant: TwColors.outline,
  );
  final mediumShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(TwRadius.medium),
  );
  const buttonText = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'Roboto',
    textTheme: _textTheme,
    colorScheme: scheme,
    scaffoldBackgroundColor: TwColors.bg,
    canvasColor: TwColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: TwColors.surface,
      foregroundColor: TwColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: TwColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: mediumShape,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: TwColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TwRadius.large),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: TwColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(TwRadius.large),
        ),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      subtitleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 13,
        color: TwColors.textMuted,
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: TwColors.surface,
      shape: mediumShape,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: TwColors.surfaceHigh,
      contentTextStyle: const TextStyle(color: TwColors.text),
      actionTextColor: TwColors.accent,
      shape: mediumShape,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: TwColors.accent,
        foregroundColor: TwColors.bg,
        minimumSize: const Size(64, 48),
        shape: mediumShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: TwColors.accent,
        side: const BorderSide(color: TwColors.outline),
        minimumSize: const Size(64, 48),
        shape: mediumShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: TwColors.accent,
        minimumSize: const Size(48, 48),
        textStyle: buttonText,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? TwColors.accent.withValues(alpha: 0.18)
              : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? TwColors.accent
              : TwColors.textMuted,
        ),
        side: const WidgetStatePropertyAll(BorderSide(color: TwColors.outline)),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontFamily: 'Roboto', fontSize: 13),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: TwColors.surfaceHigh,
      labelStyle: const TextStyle(color: TwColors.textMuted),
      hintStyle: const TextStyle(color: TwColors.textDisabled),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TwRadius.small),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TwRadius.small),
        borderSide: const BorderSide(color: TwColors.accent),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: TwColors.accent,
    ),
    dividerColor: TwColors.surfaceHigh,
  );
}
