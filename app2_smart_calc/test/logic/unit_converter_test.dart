import 'package:app2_smart_calc/logic/unit_converter.dart';
import 'package:app2_smart_calc/models/conversion_result.dart';
import 'package:app2_smart_calc/models/measurement.dart';
import 'package:flutter_test/flutter_test.dart';

double _convert(double value, MeasurementUnit from, MeasurementUnit to) {
  return UnitConverter.convert(value: value, from: from, to: to);
}

void main() {
  const c = MeasurementUnit.celsius;
  const f = MeasurementUnit.fahrenheit;
  const k = MeasurementUnit.kelvin;
  const mm = MeasurementUnit.millimetre;
  const cm = MeasurementUnit.centimetre;
  const m = MeasurementUnit.metre;
  const km = MeasurementUnit.kilometre;
  const ft = MeasurementUnit.foot;
  const mg = MeasurementUnit.milligram;
  const g = MeasurementUnit.gram;
  const kg = MeasurementUnit.kilogram;
  const t = MeasurementUnit.tonne;
  const lb = MeasurementUnit.pound;

  group('Dimension catalogue', () {
    test('groups the thirteen units into the three categories', () {
      expect(MeasurementUnit.values, hasLength(13));
      expect(Dimension.temperature.units, [c, f, k]);
      expect(Dimension.length.units, [mm, cm, m, km, ft]);
      expect(Dimension.weight.units, [mg, g, kg, t, lb]);
    });

    test('every unit belongs to exactly one dimension', () {
      final grouped = [
        ...Dimension.temperature.units,
        ...Dimension.length.units,
        ...Dimension.weight.units,
      ];
      expect(grouped.toSet(), MeasurementUnit.values.toSet());
      for (final unit in MeasurementUnit.values) {
        expect(grouped.where((u) => u == unit), hasLength(1));
      }
    });

    test('defaults pair the expected units for each category', () {
      expect(Dimension.temperature.defaultFrom, c);
      expect(Dimension.temperature.defaultTo, f);
      expect(Dimension.length.defaultFrom, m);
      expect(Dimension.length.defaultTo, ft);
      expect(Dimension.weight.defaultFrom, kg);
      expect(Dimension.weight.defaultTo, lb);
    });

    test('symbols are short, unique within a category and names are full', () {
      for (final dimension in Dimension.values) {
        final symbols = dimension.units.map((u) => u.symbol).toList();
        expect(symbols.toSet(), hasLength(symbols.length));
        expect(dimension.label, isNotEmpty);
        expect(dimension.blurb, isNotEmpty);
        for (final unit in dimension.units) {
          expect(unit.name, isNotEmpty);
          expect(unit.name, isNot(unit.symbol));
          expect(unit.dimension, dimension);
        }
      }
      expect(c.symbol, '°C');
      expect(f.symbol, '°F');
      expect(k.symbol, 'K');
      expect(ft.symbol, 'ft');
      expect(lb.symbol, 'lb');
    });

    test('only temperature units define an absolute zero', () {
      expect(c.absoluteZero, -273.15);
      expect(f.absoluteZero, -459.67);
      expect(k.absoluteZero, 0);
      expect(c.isTemperature, isTrue);
      expect(f.isTemperature, isTrue);
      expect(k.isTemperature, isTrue);
      for (final unit in [
        ...Dimension.length.units,
        ...Dimension.weight.units,
      ]) {
        expect(unit.isTemperature, isFalse);
        expect(unit.absoluteZero, isNull);
      }
    });
  });

  group('validateInput', () {
    test('asks for a value when the field is empty', () {
      expect(UnitConverter.validateInput(null, c), 'Enter a value to convert.');
      expect(UnitConverter.validateInput('', c), 'Enter a value to convert.');
      expect(
        UnitConverter.validateInput('   ', m),
        'Enter a value to convert.',
      );
    });

    test('rejects text that is not a number', () {
      expect(
        UnitConverter.validateInput('abc', c),
        'Enter a valid number (e.g. 25 or -4.5).',
      );
      expect(
        UnitConverter.validateInput('12abc', c),
        'Enter a valid number (e.g. 25 or -4.5).',
      );
      expect(
        UnitConverter.validateInput('1,5', m),
        'Enter a valid number (e.g. 25 or -4.5).',
      );
    });

    test('rejects NaN and infinities', () {
      expect(UnitConverter.validateInput('NaN', c), 'Enter a finite number.');
      expect(
        UnitConverter.validateInput('Infinity', c),
        'Enter a finite number.',
      );
      expect(
        UnitConverter.validateInput('-Infinity', c),
        'Enter a finite number.',
      );
    });

    test('accepts every temperature at or above absolute zero', () {
      expect(UnitConverter.validateInput('0', c), isNull);
      expect(UnitConverter.validateInput('-40', c), isNull);
      expect(UnitConverter.validateInput('-273.15', c), isNull);
      expect(UnitConverter.validateInput('-459.67', f), isNull);
      expect(UnitConverter.validateInput('0', k), isNull);
      expect(UnitConverter.validateInput(' 36.6 ', f), isNull);
      expect(UnitConverter.validateInput('0', k), isNull);
    });

    test('rejects temperatures below absolute zero in each scale', () {
      const message = 'Temperature is below absolute zero.';
      expect(UnitConverter.validateInput('-273.16', c), message);
      expect(UnitConverter.validateInput('-459.68', f), message);
      expect(UnitConverter.validateInput('-0.01', k), message);
      expect(UnitConverter.validateInput('-500', f), message);
    });

    test('length and weight accept zero but reject negatives', () {
      for (final unit in [
        ...Dimension.length.units,
        ...Dimension.weight.units,
      ]) {
        expect(
          UnitConverter.validateInput('0', unit),
          isNull,
          reason: unit.name,
        );
        expect(
          UnitConverter.validateInput('12.5', unit),
          isNull,
          reason: unit.name,
        );
        expect(
          UnitConverter.validateInput('-0.1', unit),
          '${unit.dimension.label} cannot be negative.',
          reason: unit.name,
        );
      }
      expect(
        UnitConverter.validateInput('-5', m),
        'Length cannot be negative.',
      );
      expect(
        UnitConverter.validateInput('-2', kg),
        'Weight cannot be negative.',
      );
    });
  });

  group('parseValue', () {
    test('parses trimmed finite numbers', () {
      expect(UnitConverter.parseValue(' 25 '), 25);
      expect(UnitConverter.parseValue('-4.5'), -4.5);
      expect(UnitConverter.parseValue('1e3'), 1000);
    });

    test('throws a ConversionException for bad text', () {
      for (final raw in ['', '  ', 'abc', 'NaN', 'Infinity']) {
        expect(
          () => UnitConverter.parseValue(raw),
          throwsA(isA<ConversionException>()),
          reason: '"$raw" should be rejected',
        );
      }
    });
  });

  group('temperature conversions', () {
    test('Celsius to Fahrenheit', () {
      expect(_convert(0, c, f), 32);
      expect(_convert(25, c, f), 77);
      expect(_convert(100, c, f), 212);
      expect(_convert(-40, c, f), -40);
      expect(_convert(37, c, f), closeTo(98.6, 1e-9));
      expect(_convert(-273.15, c, f), closeTo(-459.67, 1e-9));
    });

    test('Fahrenheit to Celsius', () {
      expect(_convert(32, f, c), 0);
      expect(_convert(212, f, c), 100);
      expect(_convert(-40, f, c), -40);
      expect(_convert(98.6, f, c), closeTo(37, 1e-9));
      expect(_convert(-459.67, f, c), closeTo(-273.15, 1e-9));
    });

    test('Celsius and Kelvin', () {
      expect(_convert(0, c, k), closeTo(273.15, 1e-12));
      expect(_convert(25, c, k), closeTo(298.15, 1e-12));
      expect(_convert(-273.15, c, k), closeTo(0, 1e-12));
      expect(_convert(0, k, c), closeTo(-273.15, 1e-12));
      expect(_convert(373.15, k, c), closeTo(100, 1e-9));
    });

    test('Fahrenheit and Kelvin', () {
      expect(_convert(32, f, k), closeTo(273.15, 1e-9));
      expect(_convert(212, f, k), closeTo(373.15, 1e-9));
      expect(_convert(273.15, k, f), closeTo(32, 1e-9));
      expect(_convert(373.15, k, f), closeTo(212, 1e-9));
    });
  });

  group('length conversions', () {
    test('metres and feet use the exact brief factors', () {
      expect(_convert(1, m, ft), 3.28084);
      expect(_convert(10, m, ft), 32.8084);
      expect(_convert(1, ft, m), closeTo(0.3048, 1e-12));
      expect(_convert(10, ft, m), closeTo(3.048, 1e-12));
    });

    test('metric prefixes are powers of ten', () {
      expect(_convert(100, cm, m), 1);
      expect(_convert(1, m, cm), 100);
      expect(_convert(1000, mm, m), 1);
      expect(_convert(1, m, mm), 1000);
      expect(_convert(1, km, m), 1000);
      expect(_convert(1000, m, km), 1);
      expect(_convert(1e6, mm, km), 1);
      expect(_convert(2.5, km, m), 2500);
    });

    test('cross-unit conversions route through metres', () {
      expect(_convert(100, cm, ft), closeTo(3.28084, 1e-12));
      expect(_convert(1, ft, cm), closeTo(30.48, 1e-12));
      expect(_convert(1, km, ft), closeTo(3280.84, 1e-9));
      expect(_convert(5280, ft, km), closeTo(1.609344, 1e-9));
    });
  });

  group('weight conversions', () {
    test('kilograms and pounds use the exact brief factors', () {
      expect(_convert(1, kg, lb), 2.20462);
      expect(_convert(70, kg, lb), closeTo(154.3234, 1e-9));
      expect(_convert(1, lb, kg), 0.453592);
      expect(_convert(150, lb, kg), closeTo(68.0388, 1e-9));
    });

    test('metric prefixes are powers of ten', () {
      expect(_convert(1000, g, kg), 1);
      expect(_convert(1, kg, g), 1000);
      expect(_convert(1000, mg, g), 1);
      expect(_convert(1, g, mg), 1000);
      expect(_convert(2, t, kg), 2000);
      expect(_convert(2000, kg, t), 2);
      expect(_convert(1e6, mg, kg), 1);
      expect(_convert(1, t, mg), 1e9);
    });

    test('cross-unit conversions route through kilograms', () {
      expect(_convert(1, lb, g), closeTo(453.592, 1e-9));
      expect(_convert(1000, g, lb), closeTo(2.20462, 1e-12));
      expect(_convert(1, t, lb), closeTo(2204.62, 1e-9));
      expect(_convert(1, lb, t), closeTo(0.000453592, 1e-15));
    });
  });

  group('identity, failures and guards', () {
    test('converting a unit to itself returns the same value', () {
      const temperatureSamples = {c: -12.5, f: 40.0, k: 300.0};
      for (final unit in MeasurementUnit.values) {
        final value = unit.isTemperature ? temperatureSamples[unit]! : 7.25;
        expect(_convert(value, unit, unit), value, reason: unit.name);
      }
    });

    test('rejects conversions between different dimensions', () {
      expect(
        () => _convert(1, m, kg),
        throwsA(
          isA<ConversionException>().having(
            (e) => e.message,
            'message',
            contains('Cannot convert Metre to Kilogram'),
          ),
        ),
      );
      expect(
        () => _convert(1, c, ft),
        throwsA(
          isA<ConversionException>().having(
            (e) => e.message,
            'message',
            contains('different quantities'),
          ),
        ),
      );
      expect(() => _convert(1, lb, km), throwsA(isA<ConversionException>()));
    });

    test('rejects invalid values even when both units match', () {
      expect(
        () => _convert(-1, m, m),
        throwsA(
          isA<ConversionException>().having(
            (e) => e.message,
            'message',
            'Length cannot be negative.',
          ),
        ),
      );
      expect(
        () => _convert(-1, kg, kg),
        throwsA(
          isA<ConversionException>().having(
            (e) => e.message,
            'message',
            'Weight cannot be negative.',
          ),
        ),
      );
      expect(
        () => _convert(-274, c, c),
        throwsA(
          isA<ConversionException>().having(
            (e) => e.message,
            'message',
            'Temperature is below absolute zero.',
          ),
        ),
      );
      expect(() => _convert(-1, k, k), throwsA(isA<ConversionException>()));
    });

    test('rejects non-finite input values', () {
      for (final value in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(
          () => _convert(value, m, ft),
          throwsA(
            isA<ConversionException>().having(
              (e) => e.message,
              'message',
              'Enter a finite number.',
            ),
          ),
        );
      }
    });

    test('guards against overflowing results', () {
      expect(
        () => _convert(1e308, t, mg),
        throwsA(
          isA<ConversionException>().having(
            (e) => e.message,
            'message',
            'That value is too large to convert. Try a smaller number.',
          ),
        ),
      );
      expect(
        () => _convert(1e305, kg, mg),
        throwsA(isA<ConversionException>()),
      );
    });

    test('round trips stay within rounding tolerance', () {
      expect(_convert(_convert(36.6, c, f), f, c), closeTo(36.6, 1e-9));
      expect(_convert(_convert(25, c, k), k, c), closeTo(25, 1e-9));
      expect(_convert(_convert(85, f, k), k, f), closeTo(85, 1e-9));
      // The brief's m↔ft and kg↔lb factors are rounded constants, so round
      // trips are accurate to roughly one part in a million, not exact.
      expect(_convert(_convert(12.5, m, ft), ft, m), closeTo(12.5, 1e-6));
      expect(_convert(_convert(70, kg, lb), lb, kg), closeTo(70, 1e-3));
      expect(_convert(_convert(4.2, cm, mm), mm, cm), closeTo(4.2, 1e-12));
    });
  });

  group('ConversionResult', () {
    ConversionResult result(
      double input,
      MeasurementUnit from,
      MeasurementUnit to,
    ) {
      return ConversionResult(
        inputValue: input,
        outputValue: _convert(input, from, to),
        from: from,
        to: to,
      );
    }

    test('formats the output, equation and ratio', () {
      final r = result(25, c, f);
      expect(r.formattedOutput, '77');
      expect(r.outputWithSymbol, '77 °F');
      expect(r.equation, '25 °C = 77 °F');

      final length = result(1, m, ft);
      expect(length.formattedOutput, '3.28084');
      expect(length.outputWithSymbol, '3.28084 ft');
      expect(length.equation, '1 m = 3.28084 ft');
      expect(length.referenceLine, '1 m = 3.28084 ft');

      final weight = result(70, kg, lb);
      expect(weight.formattedOutput, '154.3234');
      expect(weight.outputWithSymbol, '154.3234 lb');
      expect(weight.referenceLine, '1 kg = 2.20462 lb');

      expect(result(1, lb, kg).referenceLine, '1 lb = 0.453592 kg');
      expect(result(100, cm, m).referenceLine, '1 cm = 0.01 m');
    });

    test('shows the matching formula for every temperature pair', () {
      expect(result(25, c, f).referenceLine, '°F = (°C × 9/5) + 32');
      expect(result(77, f, c).referenceLine, '°C = (°F − 32) × 5/9');
      expect(result(25, c, k).referenceLine, 'K = °C + 273.15');
      expect(result(298.15, k, c).referenceLine, '°C = K − 273.15');
      expect(result(77, f, k).referenceLine, 'K = (°F − 32) × 5/9 + 273.15');
      expect(
        result(298.15, k, f).referenceLine,
        '°F = (K − 273.15) × 9/5 + 32',
      );
    });

    test('explains when both units are the same', () {
      final same = result(42, kg, kg);
      expect(same.outputWithSymbol, '42 kg');
      expect(same.equation, '42 kg = 42 kg');
      expect(same.referenceLine, 'Same unit — the value is unchanged.');
    });

    test('shows a rate line for non-temperature units', () {
      expect(result(2, km, m).referenceLine, '1 km = 1000 m');
      expect(result(1, g, mg).referenceLine, '1 g = 1000 mg');
      expect(result(1, t, lb).referenceLine, '1 t = 2204.62 lb');
    });
  });
}
