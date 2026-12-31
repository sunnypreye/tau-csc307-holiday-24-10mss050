import 'package:app2_smart_calc/design/calc_colors.dart';
import 'package:app2_smart_calc/design/smart_theme.dart';
import 'package:app2_smart_calc/features/converter/converter_page.dart';
import 'package:app2_smart_calc/features/converter/widgets/conversion_result_panel.dart';
import 'package:app2_smart_calc/features/converter/widgets/converter_input_card.dart';
import 'package:app2_smart_calc/features/gpa/gpa_page.dart';
import 'package:app2_smart_calc/features/gpa/widgets/gpa_ring.dart';
import 'package:app2_smart_calc/features/gpa/widgets/grade_picker.dart';
import 'package:app2_smart_calc/features/shell/calculator_shell.dart';
import 'package:app2_smart_calc/models/course.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_calc.dart';

int _stackIndex(WidgetTester tester) {
  return tester
          .widget<IndexedStack>(find.byKey(CalculatorShell.pageStackKey))
          .index ??
      0;
}

int _navIndex(WidgetTester tester) {
  return tester
      .widget<NavigationBar>(find.byKey(CalculatorShell.bottomNavKey))
      .selectedIndex;
}

void main() {
  group('CalculatorShell — mobile navigation', () {
    testWidgets('starts on Converter with a brand bar and bottom navigation', (
      tester,
    ) async {
      await pumpCalc(tester, size: const Size(430, 932));

      expect(find.byKey(CalculatorShell.brandBarKey), findsOneWidget);
      expect(find.byKey(CalculatorShell.bottomNavKey), findsOneWidget);
      expect(find.byKey(CalculatorShell.sideNavKey), findsNothing);

      final bar = tester.widget<NavigationBar>(
        find.byKey(CalculatorShell.bottomNavKey),
      );
      expect(bar.destinations, hasLength(2));
      expect(bar.selectedIndex, 0);
      expect(_stackIndex(tester), 0);

      // Converter is visible; the CGPA page is kept alive but offstage.
      expect(find.text('Convert without the guesswork'), findsOneWidget);
      expect(find.text('Know where your GPA stands'), findsNothing);
      expect(find.byType(ConverterPage), findsOneWidget);
      expect(find.byType(GpaPage, skipOffstage: false), findsOneWidget);
      expect(find.byType(GpaPage), findsNothing);
    });

    testWidgets('destinations are labelled Converter and CGPA', (tester) async {
      await pumpCalc(tester);

      final bar = tester.widget<NavigationBar>(
        find.byKey(CalculatorShell.bottomNavKey),
      );
      final labels = bar.destinations
          .cast<NavigationDestination>()
          .map((destination) => destination.label)
          .toList();
      expect(labels, ['Converter', 'CGPA']);

      expect(bar.destinations[0], isA<NavigationDestination>());
      expect(
        (bar.destinations[0] as NavigationDestination).tooltip,
        'Unit Converter',
      );
      expect(
        (bar.destinations[1] as NavigationDestination).tooltip,
        'Quick CGPA Calculator',
      );
    });

    testWidgets('tapping CGPA and Converter switches the IndexedStack', (
      tester,
    ) async {
      await pumpCalc(tester);

      await openGpa(tester);
      expect(_stackIndex(tester), 1);
      expect(_navIndex(tester), 1);
      expect(find.text('Know where your GPA stands'), findsOneWidget);
      expect(find.text('Convert without the guesswork'), findsNothing);
      expect(find.byKey(GpaPage.formCardKey), findsOneWidget);

      await openConverter(tester);
      expect(_stackIndex(tester), 0);
      expect(_navIndex(tester), 0);
      expect(find.text('Convert without the guesswork'), findsOneWidget);
      expect(find.text('Know where your GPA stands'), findsNothing);
    });

    testWidgets('tapping the already selected destination is a no-op', (
      tester,
    ) async {
      await pumpCalc(tester);
      await tester.tap(find.text('Converter'));
      await tester.pumpAndSettle();

      expect(_stackIndex(tester), 0);
      expect(_navIndex(tester), 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('brand bar shows the SmartCalc name and course tag', (
      tester,
    ) async {
      await pumpCalc(tester);
      final brandBar = find.byKey(CalculatorShell.brandBarKey);

      expect(
        find.descendant(of: brandBar, matching: find.text('SmartCalc')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: brandBar,
          matching: find.text('Unit & CGPA Calculator'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: brandBar, matching: find.text('TAU-CSC 307')),
        findsOneWidget,
      );
    });
  });

  group('CalculatorShell — wide side navigation', () {
    testWidgets('replaces the bottom bar with a side panel from 1000 px', (
      tester,
    ) async {
      await pumpCalc(tester, size: const Size(1280, 900));

      expect(find.byKey(CalculatorShell.sideNavKey), findsOneWidget);
      expect(find.byKey(CalculatorShell.bottomNavKey), findsNothing);
      expect(find.byKey(CalculatorShell.brandBarKey), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Convert without the guesswork'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('switches to the side panel exactly at 1000 px', (
      tester,
    ) async {
      await pumpCalc(tester, size: const Size(999, 900));
      expect(usesSideNav(tester), isFalse);
      expect(find.byKey(CalculatorShell.bottomNavKey), findsOneWidget);
      expect(find.byKey(CalculatorShell.brandBarKey), findsOneWidget);

      await pumpCalc(tester, size: const Size(1000, 900));
      expect(usesSideNav(tester), isTrue);
      expect(find.byKey(CalculatorShell.bottomNavKey), findsNothing);
      expect(find.byKey(CalculatorShell.brandBarKey), findsNothing);
    });

    testWidgets('side panel switches tools and keeps its branding', (
      tester,
    ) async {
      await pumpCalc(tester, size: const Size(1280, 900));
      final sideNav = find.byKey(CalculatorShell.sideNavKey);

      expect(
        find.descendant(of: sideNav, matching: find.text('SmartCalc')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sideNav, matching: find.text('Units & CGPA')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sideNav, matching: find.text('WORKSPACE')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sideNav, matching: find.text('Quick tip')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sideNav, matching: find.text('TAU-CSC 307')),
        findsOneWidget,
      );

      await tester.tap(find.text('CGPA'));
      await tester.pumpAndSettle();
      expect(_stackIndex(tester), 1);
      expect(find.text('Know where your GPA stands'), findsOneWidget);
      expect(find.byKey(CalculatorShell.sideNavKey), findsOneWidget);

      await tester.tap(find.text('Converter'));
      await tester.pumpAndSettle();
      expect(_stackIndex(tester), 0);
      expect(find.text('Convert without the guesswork'), findsOneWidget);
    });

    testWidgets('keeps a gpa page in wide mode without overflow', (
      tester,
    ) async {
      await pumpCalc(tester, size: const Size(1280, 900));
      await openGpa(tester);

      expect(find.byKey(GpaPage.wideLayoutKey), findsOneWidget);
      expect(find.byKey(CalculatorShell.sideNavKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps a converter page in wide mode without overflow', (
      tester,
    ) async {
      await pumpCalc(tester, size: const Size(1280, 900));

      expect(find.byKey(ConverterPage.wideLayoutKey), findsOneWidget);
      expect(find.byKey(CalculatorShell.sideNavKey), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('CalculatorShell — state retention', () {
    testWidgets('both tools keep their state while switching tabs', (
      tester,
    ) async {
      await pumpCalc(tester);
      await tester.enterText(
        find.byKey(ConverterInputCard.valueFieldKey),
        '25',
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(ConversionResultPanel.valueKey)).data,
        '77 °F',
      );

      // Convert 25 °C → 77 °F, then move to CGPA and add a course.
      await openGpa(tester);
      await tester.enterText(find.byKey(GpaPage.codeFieldKey), 'CSC301');
      await tester.enterText(find.byKey(GpaPage.creditFieldKey), '3');
      await tester.tap(find.byKey(GradePicker.optionKey(Grade.a)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(GpaPage.addButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(GpaPage.addButtonKey));
      await tester.pumpAndSettle();

      // Back to Converter: the typed value and result are still there.
      await openConverter(tester);
      expect(
        tester
            .widget<TextField>(find.byKey(ConverterInputCard.valueFieldKey))
            .controller
            ?.text,
        '25',
      );
      expect(
        tester.widget<Text>(find.byKey(ConversionResultPanel.valueKey)).data,
        '77 °F',
      );

      // And back to CGPA: the course and GPA are still there.
      await openGpa(tester);
      expect(find.text('CSC301'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(GpaRing.valueKey)).data, '5.00');
      expect(tester.takeException(), isNull);
    });

    testWidgets('converter unit choices survive tab switches', (tester) async {
      await pumpCalc(tester);
      await tester.enterText(
        find.byKey(ConverterInputCard.valueFieldKey),
        '100',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ConverterInputCard.swapButtonKey));
      await tester.pumpAndSettle();

      await openGpa(tester);
      await openConverter(tester);

      final result = tester.widget<Text>(
        find.byKey(ConversionResultPanel.valueKey),
      );
      expect(result.data, '37.777778 °C');
    });

    testWidgets('state also survives tab switches on the wide layout', (
      tester,
    ) async {
      await pumpCalc(tester, size: const Size(1280, 900));
      await tester.enterText(
        find.byKey(ConverterInputCard.valueFieldKey),
        '100',
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(ConversionResultPanel.valueKey)).data,
        '212 °F',
      );

      await openGpa(tester);
      await openConverter(tester);
      expect(
        tester.widget<Text>(find.byKey(ConversionResultPanel.valueKey)).data,
        '212 °F',
      );
    });
  });

  group('SmartCalcApp — identity', () {
    testWidgets('is titled SmartCalc with a single light custom theme', (
      tester,
    ) async {
      await pumpCalc(tester);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

      expect(app.title, 'SmartCalc');
      expect(app.debugShowCheckedModeBanner, isFalse);
      expect(app.theme?.brightness, Brightness.light);
      expect(app.darkTheme, isNull);
      expect(app.themeMode, ThemeMode.system);
      expect(app.theme?.colorScheme.primary, CalcColors.emerald);
      expect(app.theme?.scaffoldBackgroundColor, CalcColors.background);
      expect(app.theme?.textTheme.bodyMedium?.fontFamily, CalcFonts.sans);
      expect(app.theme?.textTheme.displayLarge?.fontFamily, CalcFonts.serif);
      expect(app.home, isA<CalculatorShell>());
    });

    testWidgets('renders an ivory background, not the default Material look', (
      tester,
    ) async {
      await pumpCalc(tester);
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      final context = tester.element(find.byType(CalculatorShell));
      final theme = Theme.of(context);

      expect(scaffold.backgroundColor, isNull);
      expect(theme.scaffoldBackgroundColor, CalcColors.background);
      expect(theme.colorScheme.primary, isNot(const Color(0xFF6750A4)));
      expect(find.byType(Switch), findsNothing);
      expect(find.byKey(CalculatorShell.sideNavKey), findsNothing);
    });

    testWidgets('reuses the custom Material theme for both pages', (
      tester,
    ) async {
      await pumpCalc(tester);
      final context = tester.element(find.byType(ConverterPage));
      expect(
        Theme.of(context).filledButtonTheme.style?.backgroundColor,
        isNotNull,
      );
      expect(Theme.of(context).inputDecorationTheme.filled, isTrue);
      expect(Theme.of(context).navigationBarTheme.height, 68);
    });
  });

  group('CalculatorShell — small screens', () {
    for (final size in const [Size(320, 568), Size(360, 640), Size(390, 844)]) {
      testWidgets(
        'renders both tools at ${size.width.toInt()}x${size.height.toInt()} without overflow',
        (tester) async {
          await pumpCalc(tester, size: size);
          expect(find.byKey(CalculatorShell.bottomNavKey), findsOneWidget);
          expect(tester.takeException(), isNull);

          final swap = find.byKey(ConverterInputCard.swapButtonKey);
          await tester.ensureVisible(swap);
          await tester.pumpAndSettle();
          await tester.tap(swap);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await openGpa(tester);
          expect(find.text('Know where your GPA stands'), findsOneWidget);
          expect(find.byKey(GpaPage.formCardKey), findsOneWidget);
          expect(tester.takeException(), isNull);

          await openConverter(tester);
          expect(find.text('Convert without the guesswork'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('bottom navigation stays reachable after scrolling', (
      tester,
    ) async {
      await pumpCalc(tester, size: const Size(320, 568));
      await tester.enterText(
        find.byKey(ConverterInputCard.valueFieldKey),
        '25',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(ConversionResultPanel.panelKey));
      await tester.pumpAndSettle();

      final gpaDestination = find.text('CGPA').hitTestable();
      expect(gpaDestination, findsOneWidget);
      await tester.tap(gpaDestination);
      await tester.pumpAndSettle();
      expect(_stackIndex(tester), 1);
      expect(tester.takeException(), isNull);
    });
  });
}
