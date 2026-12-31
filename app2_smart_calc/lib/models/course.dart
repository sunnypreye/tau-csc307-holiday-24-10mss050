/// Nigerian five-point grading scale used by the Quick CGPA Calculator.
enum Grade {
  a('A', 5),
  b('B', 4),
  c('C', 3),
  d('D', 2),
  e('E', 1),
  f('F', 0);

  const Grade(this.letter, this.points);

  /// Letter shown on the grade button and course tile.
  final String letter;

  /// Grade point used in the GPA formula.
  final int points;

  /// Parses a grade letter case-insensitively, returning `null` for anything
  /// outside A–F.
  static Grade? fromLetter(String value) {
    final normalised = value.trim().toUpperCase();
    for (final grade in Grade.values) {
      if (grade.letter == normalised) {
        return grade;
      }
    }
    return null;
  }
}

/// One course entered in the Quick CGPA Calculator.
class Course {
  const Course({
    required this.code,
    required this.creditUnits,
    required this.grade,
  });

  /// Course code or course name, e.g. "CSC301".
  final String code;

  /// Credit units carried by the course.
  final double creditUnits;

  /// Grade earned in the course.
  final Grade grade;

  /// Quality points contributed by this course: credit units × grade point.
  double get qualityPoints => creditUnits * grade.points;

  @override
  String toString() =>
      'Course(code: $code, creditUnits: $creditUnits, grade: ${grade.letter})';
}
