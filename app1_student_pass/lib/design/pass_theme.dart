import 'package:material_ui/material_ui.dart';

import 'palette.dart';

/// Font families bundled with the application.
abstract final class PassFonts {
  static const String sans = 'Poppins';
  static const String serif = 'DMSerifDisplay';
}

/// Builds the Light and Dark Material 3 themes for Campus Pass.
abstract final class PassTheme {
  static ThemeData light() => _build(PassPalette.light);

  static ThemeData dark() => _build(PassPalette.dark);

  static ThemeData _build(PassPalette palette) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: palette.emerald,
          brightness: palette.brightness,
        ).copyWith(
          primary: palette.emerald,
          onPrimary: Colors.white,
          secondary: palette.gold,
          onSecondary: palette.emeraldDeep,
          surface: palette.surface,
          onSurface: palette.ink,
          onSurfaceVariant: palette.inkSoft,
          error: palette.error,
          onError: Colors.white,
          outline: palette.outline,
          outlineVariant: palette.outline,
          surfaceContainerLowest: palette.surface,
          surfaceContainerLow: palette.surface,
          surfaceContainer: palette.surface,
          surfaceContainerHigh: palette.surfaceTint,
          surfaceContainerHighest: palette.surfaceTint,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      fontFamily: PassFonts.sans,
    );

    final textTheme = base.textTheme
        .apply(bodyColor: palette.ink, displayColor: palette.ink)
        .copyWith(
          displayLarge: TextStyle(
            fontFamily: PassFonts.serif,
            fontSize: 46,
            height: 1.05,
            color: palette.ink,
          ),
          displayMedium: TextStyle(
            fontFamily: PassFonts.serif,
            fontSize: 36,
            height: 1.08,
            color: palette.ink,
          ),
          headlineMedium: TextStyle(
            fontFamily: PassFonts.serif,
            fontSize: 26,
            height: 1.15,
            color: palette.ink,
          ),
          titleLarge: TextStyle(
            fontFamily: PassFonts.sans,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: palette.ink,
          ),
          titleMedium: TextStyle(
            fontFamily: PassFonts.sans,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: palette.ink,
          ),
          bodyLarge: TextStyle(
            fontFamily: PassFonts.sans,
            fontSize: 15,
            height: 1.65,
            color: palette.ink,
          ),
          bodyMedium: TextStyle(
            fontFamily: PassFonts.sans,
            fontSize: 13.5,
            height: 1.55,
            color: palette.inkSoft,
          ),
          labelLarge: TextStyle(
            fontFamily: PassFonts.sans,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
            color: palette.inkSoft,
          ),
        );

    return base.copyWith(
      textTheme: textTheme,
      iconTheme: IconThemeData(color: palette.inkSoft),
      dividerTheme: DividerThemeData(
        color: palette.outline,
        thickness: 1,
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? palette.emeraldDeep
              : palette.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? palette.gold
              : palette.emerald.withValues(alpha: 0.22);
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.emeraldDeep,
        contentTextStyle: TextStyle(
          fontFamily: PassFonts.sans,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: palette.onCard,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.emeraldDeep,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: TextStyle(
          fontFamily: PassFonts.sans,
          fontSize: 12,
          color: palette.onCard,
        ),
      ),
    );
  }
}
