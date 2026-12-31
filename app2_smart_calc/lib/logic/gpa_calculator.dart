import '../models/course.dart';

/// Immutable summary of the courses currently entered in the calculator.
class GpaSummary {
  const GpaSummary({
    required this.totalCourses,
    required this.totalCreditUnits,
    required this.totalQualityPoints,
    required this.gpa,
  });

  /// Summary used before any course has been added.
  static const GpaSummary empty = GpaSummary(
    totalCourses: 0,
    totalCreditUnits: 0,
    totalQualityPoints: 0,
    gpa: null,
  );

  final int totalCourses;
  final double totalCreditUnits;
  final double totalQualityPoints;

  /// Grade Point Average on the 5.00 scale, or `null` when there are no
  /// courses to average.
  final double? gpa;

  /// Whether at least one course has been entered.
  bool get hasCourses => totalCourses > 0;
}

/// Pure validation and GPA engine for the Quick CGPA Calculator.
///
/// Formulas (Nigerian five-point scale, A = 5 … F = 0):
/// * Quality points = credit units × grade point
/// * Total quality points = sum of course quality points
/// * Total credit units = sum of course credit units
/// * GPA = total quality points ÷ total credit units
abstract final class GpaCalculator {
  /// Safety limit for a single course's credit units.
  static const double maxCreditUnits = 100;

  static const String emptyCodeMessage = 'Enter a course code or course name.';
  static const String emptyCreditMessage = 'Enter a credit unit.';
  static const String invalidCreditMessage =
      'Enter a valid number for credit units.';
  static const String nonFiniteCreditMessage = 'Enter a finite credit unit.';
  static const String negativeCreditMessage =
      'Credit units cannot be negative.';
  static const String zeroCreditMessage =
      'Credit units must be greater than zero.';
  static const String largeCreditMessage = 'Credit units cannot exceed 100.';
  static const String missingGradeMessage = 'Select a grade.';

  /// Validates a course code or name and returns a message when invalid.
  static String? validateCourseCode(String? raw) {
    final text = raw?.trim() ?? '';
    return text.isEmpty ? emptyCodeMessage : null;
  }

  /// Validates raw credit-unit text and returns a message when invalid.
  static String? validateCreditUnits(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) {
      return emptyCreditMessage;
    }
    final value = double.tryParse(text);
    if (value == null) {
      return invalidCreditMessage;
    }
    return _validateCreditValue(value);
  }

  /// Validates a course selection and returns a message when no grade is set.
  static String? validateGrade(Grade? grade) =>
      grade == null ? missingGradeMessage : null;

  /// Whether [course] can be safely included in a GPA calculation.
  static bool isCourseValid(Course course) {
    if (course.code.trim().isEmpty) {
      return false;
    }
    final credit = course.creditUnits;
    return credit.isFinite && credit > 0 && credit <= maxCreditUnits;
  }

  /// Computes the summary for [courses].
  ///
  /// Returns [GpaSummary.empty] for an empty list. Throws an [ArgumentError]
  /// if any course has a blank code or an invalid credit value, so an
  /// unreliable GPA can never be produced silently.
  static GpaSummary summarize(Iterable<Course> courses) {
    var count = 0;
    var totalCredits = 0.0;
    var totalQualityPoints = 0.0;

    for (final course in courses) {
      if (course.code.trim().isEmpty) {
        throw ArgumentError.value(
          course.code,
          'courses',
          'Course code or name must not be blank.',
        );
      }
      final creditError = _validateCreditValue(course.creditUnits);
      if (creditError != null) {
        throw ArgumentError.value(course.creditUnits, 'courses', creditError);
      }
      count++;
      totalCredits += course.creditUnits;
      totalQualityPoints += course.qualityPoints;
    }

    if (count == 0) {
      return GpaSummary.empty;
    }
    return GpaSummary(
      totalCourses: count,
      totalCreditUnits: totalCredits,
      totalQualityPoints: totalQualityPoints,
      gpa: totalQualityPoints / totalCredits,
    );
  }

  static String? _validateCreditValue(double value) {
    if (!value.isFinite) {
      return nonFiniteCreditMessage;
    }
    if (value < 0) {
      return negativeCreditMessage;
    }
    if (value == 0) {
      return zeroCreditMessage;
    }
    if (value > maxCreditUnits) {
      return largeCreditMessage;
    }
    return null;
  }
}
