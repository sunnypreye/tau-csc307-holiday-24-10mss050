import 'package:app2_smart_calc/features/converter/converter_page.dart';
import 'package:app2_smart_calc/features/converter/widgets/conversion_result_panel.dart';
import 'package:app2_smart_calc/features/converter/widgets/converter_input_card.dart';
import 'package:app2_smart_calc/features/converter/widgets/dimension_tabs.dart';
import 'package:app2_smart_calc/features/converter/widgets/unit_picker.dart';
import 'package:app2_smart_calc/models/measurement.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_calc.dart';

Future<void> _enterValue(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(ConverterInputCard.valueFieldKey), text);
  await tester.pumpAndSettle();
}

Future<void> _chooseUnit(
  WidgetTester tester,
  Key buttonKey,
  MeasurementUnit unit,
) async {
  await tester.tap(find.byKey(buttonKey));
  await tester.pumpAndSettle();
  final option = find.byKey(UnitPickerSheet.optionKey(unit));
  await tester.ensureVisible(option);
  await tester.pumpAndSettle();
  await tester.tap(option);
  await tester.pumpAndSettle();
}

Future<void> _selectDimension(WidgetTester tester, Dimension dimension) async {
  await tester.tap(find.byKey(DimensionTabs.tabKey(dimension)));
  await tester.pumpAndSettle();
}

String? _resultValue(WidgetTester tester) {
  final finder = find.byKey(ConversionResultPanel.valueKey);
  if (finder.evaluate().isEmpty) {
    return null;
  }
  return tester.widget<Text>(finder).data;
}

String? _resultEquation(WidgetTester tester) {
  final finder = find.byKey(ConversionResultPanel.equationKey);
  if (finder.evaluate().isEmpty) {
    return null;
  }
  return tester.widget<Text>(finder).data;
}

String? _resultReference(WidgetTester tester) {
  final finder = find.byKey(ConversionResultPanel.referenceKey);
  if (finder.evaluate().isEmpty) {
    return null;
  }
  return tester.widget<Text>(finder).data;
}

String? _fieldError(WidgetTester tester) {
  return tester
      .widget<TextField>(find.byKey(ConverterInputCard.valueFieldKey))
      .decoration
      ?.errorText;
}

List<String?> _buttonTexts(WidgetTester tester, Key buttonKey) {
  return tester
      .widgetList<Text>(
        find.descendant(of: find.byKey(buttonKey), matching: find.byType(Text)),
      )
      .map((text) => text.data)
      .toList();
}

void main() {
  group('Unit Converter — opening state', () {
    testWidgets('starts on Temperature with °C → °F and a friendly prompt', (
      tester,
    ) async {
      await pumpCalc(tester);

      expect(find.text('UNIT CONVERTER'), findsOneWidget);
      expect(find.text('Convert without the guesswork'), findsOneWidget);
      expect(
        tester.widget<DimensionTabs>(find.byType(DimensionTabs)).selected,
        Dimension.temperature,
      );
      expect(_buttonTexts(tester, ConverterInputCard.fromButtonKey), [
        'FROM',
        '°C',
        'Celsius',
      ]);
      expect(_buttonTexts(tester, ConverterInputCard.toButtonKey), [
        'TO',
        '°F',
        'Fahrenheit',
      ]);

      // Nothing typed yet: prompt, not an error and not a fake result.
      expect(find.byKey(ConversionResultPanel.placeholderKey), findsOneWidget);
      expect(find.text('Ready when you are'), findsOneWidget);
      expect(find.byKey(ConversionResultPanel.valueKey), findsNothing);
      expect(find.byKey(ConversionResultPanel.errorKey), findsNothing);
      expect(_fieldError(tester), isNull);
      expect(
        tester
            .widget<TextField>(find.byKey(ConverterInputCard.valueFieldKey))
            .controller
            ?.text,
        isEmpty,
      );
    });

    testWidgets('Clear button is disabled until a value is typed', (
      tester,
    ) async {
      await pumpCalc(tester);

      TextButton clearButton() => tester.widget<TextButton>(
        find.byKey(ConverterInputCard.clearButtonKey),
      );
      expect(clearButton().onPressed, isNull);

      await _enterValue(tester, '25');
      expect(clearButton().onPressed, isNotNull);

      await tester.tap(find.byKey(ConverterInputCard.clearButtonKey));
      await tester.pumpAndSettle();
      expect(clearButton().onPressed, isNull);
    });
  });

  group('Unit Converter — live temperature conversion', () {
    testWidgets('25 °C converts to 77 °F as soon as it is typed', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, '25');

      expect(_resultValue(tester), '77 °F');
      expect(_resultEquation(tester), '25 °C = 77 °F');
      expect(_resultReference(tester), '°F = (°C × 9/5) + 32');
      expect(find.byKey(ConversionResultPanel.placeholderKey), findsNothing);
      expect(find.byKey(ConversionResultPanel.errorKey), findsNothing);
      expect(_fieldError(tester), isNull);
      expect(find.text('CONVERTED VALUE'), findsOneWidget);
      // The unit pair pill draws its arrow as an icon and shows the two
      // symbols on either side of it.
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
      final pill = find
          .ancestor(
            of: find.byIcon(Icons.arrow_forward_rounded),
            matching: find.byType(Row),
          )
          .first;
      expect(
        find.descendant(of: pill, matching: find.text('°C')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: pill, matching: find.text('°F')),
        findsOneWidget,
      );
    });

    testWidgets('updates live on every keystroke', (tester) async {
      await pumpCalc(tester);

      await _enterValue(tester, '0');
      expect(_resultValue(tester), '32 °F');

      await _enterValue(tester, '100');
      expect(_resultValue(tester), '212 °F');

      await _enterValue(tester, '25.5');
      expect(_resultValue(tester), '77.9 °F');

      await _enterValue(tester, '36.6');
      expect(_resultValue(tester), '97.88 °F');
    });

    testWidgets('handles negative temperatures and decimal input', (
      tester,
    ) async {
      await pumpCalc(tester);

      await _enterValue(tester, '-40');
      expect(_resultValue(tester), '-40 °F');
      expect(_resultEquation(tester), '-40 °C = -40 °F');

      await _enterValue(tester, '-273.15');
      expect(_resultValue(tester), '-459.67 °F');
    });

    testWidgets('shows rounding to at most six decimals and a result note', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, '1');

      expect(_resultValue(tester), '33.8 °F');
      expect(
        find.text('Results are rounded to at most 6 decimal places.'),
        findsOneWidget,
      );
    });
  });

  group('Unit Converter — validation', () {
    testWidgets('rejects non-numeric text in the field and result panel', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, 'abc');

      const message = 'Enter a valid number (e.g. 25 or -4.5).';
      expect(_fieldError(tester), message);
      expect(find.byKey(ConversionResultPanel.errorKey), findsOneWidget);
      expect(find.text("Couldn't convert that"), findsOneWidget);
      expect(find.byKey(ConversionResultPanel.valueKey), findsNothing);
      expect(_resultValue(tester), isNull);
      expect(find.text('CHECK INPUT'), findsOneWidget);
    });

    testWidgets('rejects temperatures below absolute zero', (tester) async {
      await pumpCalc(tester);

      await _enterValue(tester, '-274');
      expect(_fieldError(tester), 'Temperature is below absolute zero.');
      expect(find.byKey(ConversionResultPanel.errorKey), findsOneWidget);
      expect(_resultValue(tester), isNull);

      // At the absolute-zero boundary the conversion is valid again.
      await _enterValue(tester, '-273.15');
      expect(_fieldError(tester), isNull);
      expect(_resultValue(tester), '-459.67 °F');
      expect(find.byKey(ConversionResultPanel.errorKey), findsNothing);
    });

    testWidgets('clears the error as soon as the value becomes valid', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, 'abc');
      expect(_fieldError(tester), isNotNull);

      await _enterValue(tester, '25');
      expect(_fieldError(tester), isNull);
      expect(_resultValue(tester), '77 °F');
      expect(find.byKey(ConversionResultPanel.errorKey), findsNothing);
    });

    testWidgets('treats whitespace-only input as empty, not as an error', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, '   ');

      expect(_fieldError(tester), isNull);
      expect(find.byKey(ConversionResultPanel.placeholderKey), findsOneWidget);
      expect(find.byKey(ConversionResultPanel.errorKey), findsNothing);
    });

    testWidgets('Clear restores the prompt after an error', (tester) async {
      await pumpCalc(tester);
      await _enterValue(tester, '-500');
      expect(find.byKey(ConversionResultPanel.errorKey), findsOneWidget);

      await tester.tap(find.byKey(ConverterInputCard.clearButtonKey));
      await tester.pumpAndSettle();

      expect(find.byKey(ConversionResultPanel.placeholderKey), findsOneWidget);
      expect(find.byKey(ConversionResultPanel.errorKey), findsNothing);
      expect(_fieldError(tester), isNull);
    });
  });

  group('Unit Converter — unit pickers and swap', () {
    testWidgets('opens the bottom sheet with only the temperature units', (
      tester,
    ) async {
      await pumpCalc(tester);
      await tester.tap(find.byKey(ConverterInputCard.fromButtonKey));
      await tester.pumpAndSettle();

      expect(find.byType(UnitPickerSheet), findsOneWidget);
      expect(find.text('Convert from'), findsOneWidget);
      expect(find.text('Choose a temperature unit'), findsOneWidget);
      expect(
        find.byKey(UnitPickerSheet.optionKey(MeasurementUnit.celsius)),
        findsOneWidget,
      );
      expect(
        find.byKey(UnitPickerSheet.optionKey(MeasurementUnit.fahrenheit)),
        findsOneWidget,
      );
      expect(
        find.byKey(UnitPickerSheet.optionKey(MeasurementUnit.kelvin)),
        findsOneWidget,
      );
      expect(
        find.byKey(UnitPickerSheet.optionKey(MeasurementUnit.metre)),
        findsNothing,
      );
      expect(
        find.byKey(UnitPickerSheet.optionKey(MeasurementUnit.kilogram)),
        findsNothing,
      );
    });

    testWidgets('picking Kelvin as the From unit updates the result live', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, '273.15');
      expect(_resultValue(tester), '523.67 °F');

      await _chooseUnit(
        tester,
        ConverterInputCard.fromButtonKey,
        MeasurementUnit.kelvin,
      );

      expect(find.byType(UnitPickerSheet), findsNothing);
      expect(_buttonTexts(tester, ConverterInputCard.fromButtonKey), [
        'FROM',
        'K',
        'Kelvin',
      ]);
      expect(_resultValue(tester), '32 °F');
      expect(_resultEquation(tester), '273.15 K = 32 °F');
      expect(_resultReference(tester), '°F = (K − 273.15) × 9/5 + 32');
    });

    testWidgets('picking Kelvin as the To unit converts 25 °C to 298.15 K', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, '25');

      await _chooseUnit(
        tester,
        ConverterInputCard.toButtonKey,
        MeasurementUnit.kelvin,
      );

      expect(_buttonTexts(tester, ConverterInputCard.toButtonKey), [
        'TO',
        'K',
        'Kelvin',
      ]);
      expect(_resultValue(tester), '298.15 K');
      expect(_resultEquation(tester), '25 °C = 298.15 K');
      expect(_resultReference(tester), 'K = °C + 273.15');
    });

    testWidgets('choosing the same unit on both sides keeps the value', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, '25');

      await _chooseUnit(
        tester,
        ConverterInputCard.toButtonKey,
        MeasurementUnit.celsius,
      );

      expect(_resultValue(tester), '25 °C');
      expect(_resultEquation(tester), '25 °C = 25 °C');
      expect(_resultReference(tester), 'Same unit — the value is unchanged.');
    });

    testWidgets(
      'the To sheet is titled "Convert to" and closing it changes nothing',
      (tester) async {
        await pumpCalc(tester);
        await tester.tap(find.byKey(ConverterInputCard.toButtonKey));
        await tester.pumpAndSettle();

        expect(find.text('Convert to'), findsOneWidget);
        expect(find.text('Choose a temperature unit'), findsOneWidget);

        await tester.tap(find.byTooltip('Close unit picker'));
        await tester.pumpAndSettle();

        expect(find.byType(UnitPickerSheet), findsNothing);
        expect(_buttonTexts(tester, ConverterInputCard.toButtonKey), [
          'TO',
          '°F',
          'Fahrenheit',
        ]);
      },
    );

    testWidgets('tapping the barrier dismisses the picker without changes', (
      tester,
    ) async {
      await pumpCalc(tester);
      await tester.tap(find.byKey(ConverterInputCard.fromButtonKey));
      await tester.pumpAndSettle();

      // Top-left corner is outside the bottom sheet.
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();

      expect(find.byType(UnitPickerSheet), findsNothing);
      expect(_buttonTexts(tester, ConverterInputCard.fromButtonKey), [
        'FROM',
        '°C',
        'Celsius',
      ]);
    });

    testWidgets('swap exchanges the units and re-converts the typed value', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, '100');
      expect(_resultValue(tester), '212 °F');

      await tester.tap(find.byKey(ConverterInputCard.swapButtonKey));
      await tester.pumpAndSettle();

      expect(_buttonTexts(tester, ConverterInputCard.fromButtonKey), [
        'FROM',
        '°F',
        'Fahrenheit',
      ]);
      expect(_buttonTexts(tester, ConverterInputCard.toButtonKey), [
        'TO',
        '°C',
        'Celsius',
      ]);
      expect(_resultValue(tester), '37.777778 °C');
      expect(_resultEquation(tester), '100 °F = 37.777778 °C');
      expect(_resultReference(tester), '°C = (°F − 32) × 5/9');

      await tester.tap(find.byKey(ConverterInputCard.swapButtonKey));
      await tester.pumpAndSettle();
      expect(_resultValue(tester), '212 °F');
      expect(_buttonTexts(tester, ConverterInputCard.fromButtonKey), [
        'FROM',
        '°C',
        'Celsius',
      ]);
    });
  });

  group('Unit Converter — Length', () {
    testWidgets('selecting Length switches to m → ft and clears the field', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _enterValue(tester, '25');
      expect(_resultValue(tester), '77 °F');

      await _selectDimension(tester, Dimension.length);

      expect(
        tester.widget<DimensionTabs>(find.byType(DimensionTabs)).selected,
        Dimension.length,
      );
      expect(_buttonTexts(tester, ConverterInputCard.fromButtonKey), [
        'FROM',
        'm',
        'Metre',
      ]);
      expect(_buttonTexts(tester, ConverterInputCard.toButtonKey), [
        'TO',
        'ft',
        'Foot',
      ]);
      expect(find.byKey(ConversionResultPanel.placeholderKey), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(ConverterInputCard.valueFieldKey))
            .controller
            ?.text,
        isEmpty,
      );
      expect(find.text('Length values cannot be negative.'), findsOneWidget);
    });

    testWidgets('1 m converts to 3.28084 ft', (tester) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.length);
      await _enterValue(tester, '1');

      expect(_resultValue(tester), '3.28084 ft');
      expect(_resultEquation(tester), '1 m = 3.28084 ft');
      expect(_resultReference(tester), '1 m = 3.28084 ft');
    });

    testWidgets('10 ft converts to 3.048 m with the brief factor', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.length);
      await tester.tap(find.byKey(ConverterInputCard.swapButtonKey));
      await tester.pumpAndSettle();
      await _enterValue(tester, '10');

      expect(_resultValue(tester), '3.048 m');
      expect(_resultReference(tester), '1 ft = 0.3048 m');
    });

    testWidgets('offers all five length units in the picker', (tester) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.length);
      await tester.tap(find.byKey(ConverterInputCard.fromButtonKey));
      await tester.pumpAndSettle();

      expect(find.text('Choose a length unit'), findsOneWidget);
      for (final unit in Dimension.length.units) {
        await tester.ensureVisible(find.byKey(UnitPickerSheet.optionKey(unit)));
        expect(
          find.byKey(UnitPickerSheet.optionKey(unit)),
          findsOneWidget,
          reason: unit.name,
        );
      }
      expect(
        find.byKey(UnitPickerSheet.optionKey(MeasurementUnit.kilogram)),
        findsNothing,
      );
    });

    testWidgets('100 cm converts to 1 m and 1 km converts to 3280.84 ft', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.length);

      await _chooseUnit(
        tester,
        ConverterInputCard.fromButtonKey,
        MeasurementUnit.centimetre,
      );
      await _chooseUnit(
        tester,
        ConverterInputCard.toButtonKey,
        MeasurementUnit.metre,
      );
      await _enterValue(tester, '100');
      expect(_resultValue(tester), '1 m');
      expect(_resultReference(tester), '1 cm = 0.01 m');

      await _chooseUnit(
        tester,
        ConverterInputCard.fromButtonKey,
        MeasurementUnit.kilometre,
      );
      await _chooseUnit(
        tester,
        ConverterInputCard.toButtonKey,
        MeasurementUnit.foot,
      );
      await _enterValue(tester, '1');
      expect(_resultValue(tester), '3280.84 ft');
    });

    testWidgets('rejects negative length values', (tester) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.length);
      await _enterValue(tester, '-5');

      expect(_fieldError(tester), 'Length cannot be negative.');
      expect(find.byKey(ConversionResultPanel.errorKey), findsOneWidget);
      expect(_resultValue(tester), isNull);

      await _enterValue(tester, '0');
      expect(_fieldError(tester), isNull);
      expect(_resultValue(tester), '0 ft');
    });
  });

  group('Unit Converter — Weight', () {
    testWidgets('selecting Weight switches to kg → lb', (tester) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.weight);

      expect(_buttonTexts(tester, ConverterInputCard.fromButtonKey), [
        'FROM',
        'kg',
        'Kilogram',
      ]);
      expect(_buttonTexts(tester, ConverterInputCard.toButtonKey), [
        'TO',
        'lb',
        'Pound',
      ]);
      expect(find.text('Weight values cannot be negative.'), findsOneWidget);
    });

    testWidgets('1 kg converts to 2.20462 lb and 70 kg to 154.3234 lb', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.weight);

      await _enterValue(tester, '1');
      expect(_resultValue(tester), '2.20462 lb');
      expect(_resultEquation(tester), '1 kg = 2.20462 lb');
      expect(_resultReference(tester), '1 kg = 2.20462 lb');

      await _enterValue(tester, '70');
      expect(_resultValue(tester), '154.3234 lb');
    });

    testWidgets('150 lb converts to 68.0388 kg', (tester) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.weight);
      await tester.tap(find.byKey(ConverterInputCard.swapButtonKey));
      await tester.pumpAndSettle();
      await _enterValue(tester, '150');

      expect(_resultValue(tester), '68.0388 kg');
      expect(_resultReference(tester), '1 lb = 0.453592 kg');
    });

    testWidgets('offers all five weight units in the picker', (tester) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.weight);
      await tester.tap(find.byKey(ConverterInputCard.toButtonKey));
      await tester.pumpAndSettle();

      expect(find.text('Choose a weight unit'), findsOneWidget);
      for (final unit in Dimension.weight.units) {
        await tester.ensureVisible(find.byKey(UnitPickerSheet.optionKey(unit)));
        expect(
          find.byKey(UnitPickerSheet.optionKey(unit)),
          findsOneWidget,
          reason: unit.name,
        );
      }
      expect(
        find.byKey(UnitPickerSheet.optionKey(MeasurementUnit.metre)),
        findsNothing,
      );
    });

    testWidgets('rejects negative weight values', (tester) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.weight);
      await _enterValue(tester, '-0.5');

      expect(_fieldError(tester), 'Weight cannot be negative.');
      expect(find.byKey(ConversionResultPanel.errorKey), findsOneWidget);
    });

    testWidgets('converts tonnes to milligrams and guards against overflow', (
      tester,
    ) async {
      await pumpCalc(tester);
      await _selectDimension(tester, Dimension.weight);
      await _chooseUnit(
        tester,
        ConverterInputCard.fromButtonKey,
        MeasurementUnit.tonne,
      );
      await _chooseUnit(
        tester,
        ConverterInputCard.toButtonKey,
        MeasurementUnit.milligram,
      );

      await _enterValue(tester, '2');
      expect(_resultValue(tester), '2000000000 mg');

      await _enterValue(tester, '1e308');
      expect(
        _fieldError(tester),
        'That value is too large to convert. Try a smaller number.',
      );
      expect(find.byKey(ConversionResultPanel.errorKey), findsOneWidget);
      expect(_resultValue(tester), isNull);
    });
  });

  group('Unit Converter — layout', () {
    testWidgets('stacks input and result on a phone', (tester) async {
      await pumpCalc(tester, size: const Size(430, 932));

      expect(find.byKey(ConverterPage.stackedLayoutKey), findsOneWidget);
      expect(find.byKey(ConverterPage.wideLayoutKey), findsNothing);

      final input = tester.getRect(find.byKey(ConverterInputCard.cardKey));
      final result = tester.getRect(find.byKey(ConversionResultPanel.panelKey));
      expect(result.top, greaterThan(input.bottom));
      expect(input.left, closeTo(result.left, 0.01));
      expect(tester.takeException(), isNull);
    });

    testWidgets('places input beside result on a wide window', (tester) async {
      await pumpCalc(tester, size: const Size(1280, 900));

      expect(find.byKey(ConverterPage.wideLayoutKey), findsOneWidget);
      expect(find.byKey(ConverterPage.stackedLayoutKey), findsNothing);

      final input = tester.getRect(find.byKey(ConverterInputCard.cardKey));
      final result = tester.getRect(find.byKey(ConversionResultPanel.panelKey));
      expect(result.left, greaterThan(input.right));
      expect(result.top, closeTo(input.top, 0.01));
      expect(tester.takeException(), isNull);
    });

    testWidgets('switches layout exactly at 820 px of content width', (
      tester,
    ) async {
      // 32 px horizontal padding on each side in this width range.
      await pumpCalcHome(
        tester,
        const Scaffold(body: ConverterPage()),
        size: const Size(884, 900),
      );
      expect(find.byKey(ConverterPage.wideLayoutKey), findsOneWidget);

      await pumpCalcHome(
        tester,
        const Scaffold(body: ConverterPage()),
        size: const Size(883, 900),
      );
      expect(find.byKey(ConverterPage.stackedLayoutKey), findsOneWidget);
    });

    testWidgets('works without overflow on a 320x568 phone', (tester) async {
      await pumpCalc(tester, size: const Size(320, 568));

      expect(tester.takeException(), isNull);
      final tabs = tester.getRect(
        find.byKey(DimensionTabs.tabKey(Dimension.temperature)),
      );
      expect(tabs.width, greaterThan(60));
      expect(
        tester
            .getRect(find.byKey(DimensionTabs.tabKey(Dimension.weight)))
            .right,
        lessThanOrEqualTo(320),
      );

      await _enterValue(tester, '25');
      expect(_resultValue(tester), '77 °F');
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.byKey(ConversionResultPanel.panelKey));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(ConversionResultPanel.panelKey)).right,
        lessThanOrEqualTo(320),
      );

      // Category tabs and unit pickers remain usable at the smallest size.
      await tester.ensureVisible(
        find.byKey(DimensionTabs.tabKey(Dimension.weight)),
      );
      await tester.pumpAndSettle();
      await _selectDimension(tester, Dimension.weight);
      await _enterValue(tester, '1');
      await tester.ensureVisible(find.byKey(ConverterInputCard.toButtonKey));
      await tester.pumpAndSettle();
      await _chooseUnit(
        tester,
        ConverterInputCard.toButtonKey,
        MeasurementUnit.gram,
      );
      expect(_resultValue(tester), '1000 g');
      expect(tester.takeException(), isNull);
    });
  });
}
