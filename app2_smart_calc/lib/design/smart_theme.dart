import 'package:material_ui/material_ui.dart';

import 'calc_colors.dart';

/// Font families bundled with SmartCalc.
abstract final class CalcFonts {
  static const String sans = 'Poppins';
  static const String serif = 'DMSerifDisplay';
}

/// Builds the Material 3 light theme used by both SmartCalc tools.
abstract final class SmartTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: CalcColors.emerald,
          brightness: Brightness.light,
        ).copyWith(
          primary: CalcColors.emerald,
          onPrimary: Colors.white,
          secondary: CalcColors.gold,
          onSecondary: CalcColors.emeraldDeep,
          surface: CalcColors.surface,
          onSurface: CalcColors.ink,
          onSurfaceVariant: CalcColors.inkSoft,
          error: CalcColors.error,
          onError: Colors.white,
          outline: CalcColors.outline,
          outlineVariant: CalcColors.outline,
          surfaceContainerLowest: CalcColors.surface,
          surfaceContainerLow: CalcColors.surface,
          surfaceContainer: CalcColors.surface,
          surfaceContainerHigh: CalcColors.surfaceTint,
          surfaceContainerHighest: CalcColors.surfaceTint,
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: CalcColors.background,
      canvasColor: CalcColors.background,
      fontFamily: CalcFonts.sans,
    );

    final textTheme = base.textTheme
        .apply(bodyColor: CalcColors.ink, displayColor: CalcColors.ink)
        .copyWith(
          displayLarge: const TextStyle(
            fontFamily: CalcFonts.serif,
            fontSize: 46,
            height: 1.05,
            color: CalcColors.ink,
          ),
          displayMedium: const TextStyle(
            fontFamily: CalcFonts.serif,
            fontSize: 36,
            height: 1.08,
            color: CalcColors.ink,
          ),
          headlineMedium: const TextStyle(
            fontFamily: CalcFonts.serif,
            fontSize: 26,
            height: 1.15,
            color: CalcColors.ink,
          ),
          titleLarge: const TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: CalcColors.ink,
          ),
          titleMedium: const TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: CalcColors.ink,
          ),
          bodyLarge: const TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 15,
            height: 1.6,
            color: CalcColors.ink,
          ),
          bodyMedium: const TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 13.5,
            height: 1.55,
            color: CalcColors.inkSoft,
          ),
          labelLarge: const TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: CalcColors.inkSoft,
          ),
        );

    return base.copyWith(
      textTheme: textTheme,
      iconTheme: const IconThemeData(color: CalcColors.inkSoft),
      dividerTheme: const DividerThemeData(
        color: CalcColors.outline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CalcColors.surfaceTint,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: const TextStyle(
          fontFamily: CalcFonts.sans,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: CalcColors.inkMuted,
        ),
        errorStyle: const TextStyle(
          fontFamily: CalcFonts.sans,
          fontSize: 11.5,
          height: 1.35,
          fontWeight: FontWeight.w500,
          color: CalcColors.error,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CalcColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CalcColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CalcColors.emerald, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CalcColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CalcColors.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CalcColors.emerald,
          foregroundColor: CalcColors.onDark,
          disabledBackgroundColor: CalcColors.outline,
          disabledForegroundColor: CalcColors.inkMuted,
          elevation: 0,
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: const TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: CalcColors.emerald,
          minimumSize: const Size(40, 36),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: CalcColors.inkSoft,
          minimumSize: const Size(38, 38),
          padding: EdgeInsets.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: CalcColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: CalcColors.emeraldTint,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? CalcColors.emerald : CalcColors.inkSoft,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 23,
            color: selected ? CalcColors.emerald : CalcColors.inkSoft,
          );
        }),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: CalcColors.emeraldDeep,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: const TextStyle(
          fontFamily: CalcFonts.sans,
          fontSize: 12,
          color: CalcColors.onDark,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: CalcColors.emeraldDeep,
        contentTextStyle: const TextStyle(
          fontFamily: CalcFonts.sans,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: CalcColors.onDark,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 84),
      ),
    );
  }
}
