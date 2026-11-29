import 'package:flutter/material.dart';
import 'app_palette.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

class AppTheme {
  static ThemeData get light => _build(AppPalette.light, Brightness.light);
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness b) {
    final text = AppTypography.textTheme(p.ink);
    final btnShape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.button));

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      scaffoldBackgroundColor: p.bg,
      textTheme: text,
      colorScheme: ColorScheme(
        brightness: b,
        primary: p.rust,
        onPrimary: Colors.white,
        secondary: p.rustDark,
        onSecondary: Colors.white,
        error: p.bad,
        onError: Colors.white,
        surface: p.card,
        onSurface: p.ink,
      ),
      extensions: [p],
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: text.titleSmall,
      ),
      // Cards: no border, no shadow.
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.card)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.rust,
          foregroundColor: Colors.white,
          disabledBackgroundColor: p.line,
          disabledForegroundColor: p.muted,
          minimumSize: const Size.fromHeight(Sizes.buttonHeight),
          shape: btnShape,
          textStyle: text.titleSmall,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          side: BorderSide(color: p.line),
          minimumSize: const Size.fromHeight(Sizes.buttonHeight),
          shape: btnShape,
          textStyle: text.titleSmall,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
            foregroundColor: p.rust, textStyle: text.titleSmall),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.card,
        selectedColor: p.rustTint,
        side: BorderSide(color: p.line),
        shape: const StadiumBorder(),
        labelStyle: text.labelLarge,
        showCheckmark: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.card,
        hintStyle: text.bodyLarge?.copyWith(color: p.muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Radii.card),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Radii.card),
            borderSide: BorderSide(color: p.rust, width: 1.5)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(Radii.sheet))),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.card,
        indicatorColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((s) =>
            text.labelSmall?.copyWith(
                color: s.contains(WidgetState.selected) ? p.rust : p.muted)),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            size: Sizes.icon,
            color: s.contains(WidgetState.selected) ? p.rust : p.muted)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? p.ok : p.line),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.hero,
        contentTextStyle: text.bodyLarge?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.card)),
      ),
    );
  }
}
