import 'package:dial_in/core/theme/dial_in_colors.dart';
import 'package:dial_in/core/theme/dial_in_tokens.dart';
import 'package:flutter/material.dart';

abstract final class DialInFonts {
  static const display = 'BricolageGrotesque';
  static const body = 'Inter';
}

/// Material 3 theme skinned with the cheat-sheet brand.
abstract final class DialInTheme {
  static ThemeData light({SurfaceDepth depth = SurfaceDepth.satin}) {
    const ink = DialInColors.ink;
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: DialInColors.yellow,
      onPrimary: ink,
      primaryContainer: Color(0xFFFFE7A6),
      onPrimaryContainer: ink,
      secondary: DialInColors.latte,
      onSecondary: ink,
      secondaryContainer: Color(0xFFF0D9BC),
      onSecondaryContainer: ink,
      tertiary: DialInColors.orange,
      onTertiary: ink,
      tertiaryContainer: Color(0xFFFFC9A3),
      onTertiaryContainer: ink,
      error: DialInColors.error,
      onError: DialInColors.cream,
      surface: DialInColors.cream,
      onSurface: ink,
      surfaceContainerLowest: Color(0xFFFFFDF8),
      surfaceContainerLow: Color(0xFFFFF4E0),
      surfaceContainer: Color(0xFFFCEFD8),
      surfaceContainerHigh: Color(0xFFF7E8CD),
      surfaceContainerHighest: Color(0xFFF1E0C2),
      onSurfaceVariant: Color(0xFF5A4E44),
      outline: ink,
      outlineVariant: Color(0xFFCBB89E),
      shadow: ink,
      inverseSurface: ink,
      onInverseSurface: DialInColors.cream,
      inversePrimary: DialInColors.roast,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: DialInFonts.body,
      scaffoldBackgroundColor: DialInColors.cream,
    );

    TextStyle display(TextStyle? s) => (s ?? const TextStyle()).copyWith(
      fontFamily: DialInFonts.display,
      fontWeight: FontWeight.w800,
      color: ink,
      letterSpacing: -0.5,
      height: 1.05,
    );

    final text = base.textTheme.apply(bodyColor: ink, displayColor: ink);
    final textTheme = text.copyWith(
      displayLarge: display(text.displayLarge),
      displayMedium: display(text.displayMedium),
      displaySmall: display(text.displaySmall),
      headlineLarge: display(text.headlineLarge),
      headlineMedium: display(text.headlineMedium),
      headlineSmall: display(text.headlineSmall),
      titleLarge: display(text.titleLarge),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );

    return base.copyWith(
      textTheme: textTheme,
      extensions: [DialInTokens.light.copyWith(depth: depth)],
      appBarTheme: AppBarTheme(
        backgroundColor: DialInColors.cream,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      dividerTheme: const DividerThemeData(color: ink, thickness: 2),
      // Material draws text and outlined buttons, focused labels and the
      // cursor in the primary colour, and yellow on cream is hard to read:
      // they are ink here.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          textStyle: textTheme.labelLarge,
          side: const BorderSide(color: ink, width: 2),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        floatingLabelStyle: TextStyle(color: ink),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: ink, width: 2),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: ink,
        selectionColor: Color(0x66FFD25E),
        selectionHandleColor: DialInColors.orange,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: DialInColors.cream,
        ),
        behavior: SnackBarBehavior.floating,
        actionTextColor: DialInColors.yellow,
      ),
    );
  }
}
