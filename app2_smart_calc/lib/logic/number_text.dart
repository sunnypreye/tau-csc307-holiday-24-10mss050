/// Number formatting helpers shared by the converter and the CGPA calculator.
///
/// Results are rounded to at most six decimal places with trailing zeros
/// removed (so `77.0` becomes `77` and `32.808400` becomes `32.8084`). Very
/// large or very small magnitudes use compact scientific notation. Negative
/// zero is always displayed as `0`.
abstract final class NumberText {
  /// Formats a finite [value] for display.
  ///
  /// Throws an [ArgumentError] for `NaN` and infinities so an invalid value
  /// can never leak into the interface.
  static String format(double value, {int maxDecimals = 6}) {
    if (!value.isFinite) {
      throw ArgumentError.value(
        value,
        'value',
        'Only finite numbers can be formatted.',
      );
    }
    if (maxDecimals < 0) {
      throw RangeError.value(
        maxDecimals,
        'maxDecimals',
        'Must not be negative.',
      );
    }
    if (value == 0) {
      return '0';
    }

    final magnitude = value.abs();
    if (magnitude >= 1e12 || magnitude < 1e-6) {
      return _trimScientific(value.toStringAsExponential(6));
    }

    var text = value.toStringAsFixed(maxDecimals);
    if (text.contains('.')) {
      text = text.replaceFirst(RegExp(r'0+$'), '');
      text = text.replaceFirst(RegExp(r'\.$'), '');
    }
    return text == '-0' ? '0' : text;
  }

  /// Formats a GPA to exactly two decimal places, e.g. `4.60`.
  static String gpa(double value) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, 'value', 'GPA must be finite.');
    }
    return value.toStringAsFixed(2);
  }

  /// Formats credit units with a singular or plural label, e.g. "3 credit
  /// units" or "1 credit unit".
  static String creditUnits(double value) {
    final label = value == 1 ? 'credit unit' : 'credit units';
    return '${format(value)} $label';
  }

  /// Formats quality points with a singular or plural label, e.g.
  /// "15 quality points" or "1 quality point".
  static String qualityPoints(double value) {
    final label = value == 1 ? 'quality point' : 'quality points';
    return '${format(value)} $label';
  }

  static String _trimScientific(String text) {
    final parts = text.split('e');
    var mantissa = parts.first;
    if (mantissa.contains('.')) {
      mantissa = mantissa.replaceFirst(RegExp(r'0+$'), '');
      mantissa = mantissa.replaceFirst(RegExp(r'\.$'), '');
    }
    return '${mantissa}e${parts[1]}';
  }
}
