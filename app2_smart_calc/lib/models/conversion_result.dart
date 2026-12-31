import '../logic/number_text.dart';
import '../logic/unit_converter.dart';
import 'measurement.dart';

/// Immutable snapshot of one successful conversion, ready for display.
class ConversionResult {
  const ConversionResult({
    required this.inputValue,
    required this.outputValue,
    required this.from,
    required this.to,
  });

  final double inputValue;
  final double outputValue;
  final MeasurementUnit from;
  final MeasurementUnit to;

  /// Formatted output, e.g. "77".
  String get formattedOutput => NumberText.format(outputValue);

  /// Output with its unit symbol, e.g. "77 °F".
  String get outputWithSymbol => '$formattedOutput ${to.symbol}';

  /// Full equation, e.g. "25 °C = 77 °F".
  String get equation =>
      '${NumberText.format(inputValue)} ${from.symbol} = '
      '${NumberText.format(outputValue)} ${to.symbol}';

  /// A short reference line: the formula for temperature pairs, a unit rate
  /// for length and weight, or a note when both units are identical.
  String get referenceLine {
    if (from == to) {
      return 'Same unit — the value is unchanged.';
    }
    if (from.isTemperature) {
      return _temperatureFormula;
    }
    final rate = UnitConverter.convert(value: 1, from: from, to: to);
    return '1 ${from.symbol} = ${NumberText.format(rate)} ${to.symbol}';
  }

  String get _temperatureFormula => switch ((from, to)) {
    (MeasurementUnit.celsius, MeasurementUnit.fahrenheit) =>
      '°F = (°C × 9/5) + 32',
    (MeasurementUnit.fahrenheit, MeasurementUnit.celsius) =>
      '°C = (°F − 32) × 5/9',
    (MeasurementUnit.celsius, MeasurementUnit.kelvin) => 'K = °C + 273.15',
    (MeasurementUnit.kelvin, MeasurementUnit.celsius) => '°C = K − 273.15',
    (MeasurementUnit.fahrenheit, MeasurementUnit.kelvin) =>
      'K = (°F − 32) × 5/9 + 273.15',
    (MeasurementUnit.kelvin, MeasurementUnit.fahrenheit) =>
      '°F = (K − 273.15) × 9/5 + 32',
    _ => 'Temperature conversion',
  };
}
