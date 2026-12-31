import 'package:app1_student_pass/design/palette.dart';
import 'package:app1_student_pass/design/pass_theme.dart';
import 'package:app1_student_pass/design/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PassTheme', () {
    test('light theme uses the light palette and brand colours', () {
      final theme = PassTheme.light();
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, PassPalette.light.background);
      expect(theme.colorScheme.primary, PassPalette.light.emerald);
      expect(theme.colorScheme.secondary, PassPalette.light.gold);
      expect(theme.colorScheme.surface, PassPalette.light.surface);
      expect(theme.colorScheme.onSurface, PassPalette.light.ink);
    });

    test('dark theme uses the dark palette and brand colours', () {
      final theme = PassTheme.dark();
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, PassPalette.dark.background);
      expect(theme.colorScheme.primary, PassPalette.dark.emerald);
      expect(theme.colorScheme.secondary, PassPalette.dark.gold);
      expect(theme.colorScheme.surface, PassPalette.dark.surface);
      expect(theme.colorScheme.onSurface, PassPalette.dark.ink);
    });

    test('bundles Poppins for body text and DM Serif Display for headings', () {
      for (final theme in [PassTheme.light(), PassTheme.dark()]) {
        expect(theme.textTheme.bodyLarge?.fontFamily, PassFonts.sans);
        expect(theme.textTheme.bodyMedium?.fontFamily, PassFonts.sans);
        expect(theme.textTheme.labelLarge?.fontFamily, PassFonts.sans);
        expect(theme.textTheme.displayLarge?.fontFamily, PassFonts.serif);
        expect(theme.textTheme.headlineMedium?.fontFamily, PassFonts.serif);
      }
    });

    test('the switch thumb and track follow the theme palette', () {
      final light = PassTheme.light();
      final dark = PassTheme.dark();

      expect(
        light.switchTheme.trackColor?.resolve({WidgetState.selected}),
        PassPalette.light.gold,
      );
      expect(
        light.switchTheme.thumbColor?.resolve({WidgetState.selected}),
        PassPalette.light.emeraldDeep,
      );
      expect(
        dark.switchTheme.trackColor?.resolve({WidgetState.selected}),
        PassPalette.dark.gold,
      );
      expect(
        dark.switchTheme.thumbColor?.resolve({WidgetState.selected}),
        PassPalette.dark.emeraldDeep,
      );
    });
  });

  group('PassPalette', () {
    test('light and dark palettes are distinct and fully specified', () {
      expect(PassPalette.light.brightness, Brightness.light);
      expect(PassPalette.dark.brightness, Brightness.dark);
      expect(PassPalette.light.background, isNot(PassPalette.dark.background));
      expect(PassPalette.light.surface, isNot(PassPalette.dark.surface));
      expect(PassPalette.light.ink, isNot(PassPalette.dark.ink));
      expect(PassPalette.light.emerald, isNot(PassPalette.dark.emerald));
    });

    testWidgets('of(context) resolves the palette for the active brightness', (
      tester,
    ) async {
      late PassPalette resolved;
      await tester.pumpWidget(
        MaterialApp(
          theme: PassTheme.light(),
          home: Builder(
            builder: (context) {
              resolved = PassPalette.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved, same(PassPalette.light));
    });
  });

  group('ThemeController', () {
    test('starts in system mode', () {
      final controller = ThemeController();
      addTearDown(controller.dispose);
      expect(controller.mode, ThemeMode.system);
      expect(controller.isDark, isFalse);
    });

    test('brightnessFor resolves explicit and system modes', () {
      final controller = ThemeController();
      addTearDown(controller.dispose);

      expect(controller.brightnessFor(Brightness.dark), Brightness.dark);
      expect(controller.brightnessFor(Brightness.light), Brightness.light);

      controller.setDarkMode(true);
      expect(controller.mode, ThemeMode.dark);
      expect(controller.isDark, isTrue);
      expect(controller.brightnessFor(Brightness.light), Brightness.dark);

      controller.setDarkMode(false);
      expect(controller.mode, ThemeMode.light);
      expect(controller.isDark, isFalse);
      expect(controller.brightnessFor(Brightness.dark), Brightness.light);
    });

    test('notifies listeners only when the mode changes', () {
      final controller = ThemeController();
      addTearDown(controller.dispose);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setDarkMode(true);
      controller.setDarkMode(true);
      expect(notifications, 1);

      controller.setDarkMode(false);
      controller.setDarkMode(false);
      expect(notifications, 2);
    });

    test('toggle flips between explicit light and dark modes', () {
      final controller = ThemeController(initialMode: ThemeMode.light);
      addTearDown(controller.dispose);

      controller.toggle();
      expect(controller.mode, ThemeMode.dark);
      controller.toggle();
      expect(controller.mode, ThemeMode.light);
    });
  });

  group('ThemeScope', () {
    testWidgets('exposes the controller and rebuilds dependants', (
      tester,
    ) async {
      final controller = ThemeController(initialMode: ThemeMode.light);
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        ThemeScope(
          controller: controller,
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                final scope = ThemeScope.of(context);
                return Text('Mode: ${scope.mode.name}');
              },
            ),
          ),
        ),
      );
      expect(find.text('Mode: light'), findsOneWidget);

      controller.setDarkMode(true);
      await tester.pump();
      expect(find.text('Mode: dark'), findsOneWidget);
    });
  });
}
