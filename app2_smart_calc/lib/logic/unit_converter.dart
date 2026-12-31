import '../models/measurement.dart';

/// Error raised when a value cannot be converted or is not valid input.
class ConversionException implements Exception {
  const ConversionException(this.message);

  /// User-friendly explanation that can be shown directly in the interface.
  final String message;

  @override
  String toString() => 'ConversionException: $message';
}

/// Pure conversion and validation engine for the Unit Converter.
///
/// It contains no Flutter widgets, which keeps the mathematics easy to test
/// independently of the interface.
///
/// Rules:
/// * Temperature is converted through kelvin and may be negative down to
///   absolute zero (-273.15 °C, -459.67 °F or 0 K).
/// * Length and weight may be zero or positive; negative values are rejected.
/// * Cross-dimension conversions, non-finite inputs and overflowing results
///   are rejected with a [ConversionException].
abstract final class UnitConverter {
  /// Validates raw text typed into the value field for a conversion from
  /// [from].
  ///
  /// Returns `null` when [raw] is valid, otherwise a user-friendly message.
  static String? validateInput(String? raw, MeasurementUnit from) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter a value to convert.';
    }

    final value = double.tryParse(text);
    if (value == null) {
      return 'Enter a valid number (e.g. 25 or -4.5).';
    }
    if (!value.isFinite) {
      return 'Enter a finite number.';
    }
    if (!from.isTemperature && value < 0) {
      return '${from.dimension.label} cannot be negative.';
    }
    final zero = from.absoluteZero;
    if (zero != null && value < zero) {
      return 'Temperature is below absolute zero.';
    }
    return null;
  }

  /// Parses validated text into a finite [double].
  ///
  /// Throws a [ConversionException] when the text is not a finite number.
  static double parseValue(String raw) {
    final value = double.tryParse(raw.trim());
    if (value == null || !value.isFinite) {
      throw const ConversionException('Enter a valid, finite number.');
    }
    return value;
  }

  /// Converts [value] from [from] to [to].
  static double convert({
    required double value,
    required MeasurementUnit from,
    required MeasurementUnit to,
  }) {
    if (from.dimension != to.dimension) {
      throw ConversionException(
        'Cannot convert ${from.name} to ${to.name}: '
        'they measure different quantities.',
      );
    }
    if (!value.isFinite) {
      throw const ConversionException('Enter a finite number.');
    }
    if (!from.isTemperature && value < 0) {
      throw ConversionException('${from.dimension.label} cannot be negative.');
    }
    final zero = from.absoluteZero;
    if (zero != null && value < zero) {
      throw const ConversionException('Temperature is below absolute zero.');
    }
    if (from == to) {
      return value;
    }

    final result = to.fromBase(from.toBase(value));
    if (!result.isFinite) {
      throw const ConversionException(
        'That value is too large to convert. Try a smaller number.',
      );
    }
    return result;
  }
}
