import 'package:app2_smart_calc/logic/number_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NumberText.format', () {
    test('formats whole numbers without a decimal point', () {
      expect(NumberText.format(77.0), '77');
      expect(NumberText.format(100), '100');
      expect(NumberText.format(0), '0');
      expect(NumberText.format(-40), '-40');
    });

    test('trims trailing zeros and never shows negative zero', () {
      expect(NumberText.format(32.808400), '32.8084');
      expect(NumberText.format(2.5000), '2.5');
      expect(NumberText.format(0.3048), '0.3048');
      expect(NumberText.format(-0.0), '0');
      expect(NumberText.format(-0.0000001), '-1e-7');
    });

    test('rounds to at most six decimal places', () {
      expect(NumberText.format(1 / 3), '0.333333');
      expect(NumberText.format(2 / 3), '0.666667');
      expect(NumberText.format(37.77777777777778), '37.777778');
      expect(NumberText.format(0.000001), '0.000001');
      expect(NumberText.format(0.0000014), '0.000001');
    });

    test('respects a custom maximum number of decimals', () {
      expect(NumberText.format(1 / 3, maxDecimals: 2), '0.33');
      expect(NumberText.format(2.5, maxDecimals: 0), '3');
      expect(NumberText.format(32.8084, maxDecimals: 3), '32.808');
    });

    test('uses compact scientific notation for very large and tiny values', () {
      expect(NumberText.format(1e12), '1e+12');
      expect(NumberText.format(1.5e15), '1.5e+15');
      expect(NumberText.format(1e-7), '1e-7');
      expect(NumberText.format(2.5e-9), '2.5e-9');
      expect(NumberText.format(-1e-7), '-1e-7');
    });

    test('rejects NaN, infinities and negative decimal counts', () {
      expect(() => NumberText.format(double.nan), throwsArgumentError);
      expect(() => NumberText.format(double.infinity), throwsArgumentError);
      expect(
        () => NumberText.format(double.negativeInfinity),
        throwsArgumentError,
      );
      expect(() => NumberText.format(1.5, maxDecimals: -1), throwsRangeError);
    });
  });

  group('NumberText.gpa', () {
    test('always shows two decimal places', () {
      expect(NumberText.gpa(5), '5.00');
      expect(NumberText.gpa(4.6), '4.60');
      expect(NumberText.gpa(0), '0.00');
      expect(NumberText.gpa(4.666666), '4.67');
      expect(NumberText.gpa(2.345), '2.35');
      expect(NumberText.gpa(3.214), '3.21');
    });

    test('rejects non-finite values', () {
      expect(() => NumberText.gpa(double.nan), throwsArgumentError);
      expect(() => NumberText.gpa(double.infinity), throwsArgumentError);
    });
  });

  group('NumberText labels', () {
    test('uses singular and plural credit unit labels', () {
      expect(NumberText.creditUnits(1), '1 credit unit');
      expect(NumberText.creditUnits(3), '3 credit units');
      expect(NumberText.creditUnits(2.5), '2.5 credit units');
      expect(NumberText.creditUnits(0), '0 credit units');
    });

    test('uses singular and plural quality point labels', () {
      expect(NumberText.qualityPoints(1), '1 quality point');
      expect(NumberText.qualityPoints(15), '15 quality points');
      expect(NumberText.qualityPoints(12.5), '12.5 quality points');
      expect(NumberText.qualityPoints(0), '0 quality points');
    });
  });
}
