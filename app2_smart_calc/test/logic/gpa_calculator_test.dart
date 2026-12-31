import 'package:app2_smart_calc/logic/gpa_calculator.dart';
import 'package:app2_smart_calc/models/course.dart';
import 'package:flutter_test/flutter_test.dart';

Course _course(String code, double units, Grade grade) =>
    Course(code: code, creditUnits: units, grade: grade);

Matcher _throwsArgumentError() => throwsArgumentError;

void main() {
  group('Grade scale', () {
    test('uses the Nigerian five-point scale A=5 … F=0', () {
      expect(Grade.values.map((g) => g.letter), ['A', 'B', 'C', 'D', 'E', 'F']);
      expect(Grade.values.map((g) => g.points), [5, 4, 3, 2, 1, 0]);
      expect(Grade.a.points, 5);
      expect(Grade.b.points, 4);
      expect(Grade.c.points, 3);
      expect(Grade.d.points, 2);
      expect(Grade.e.points, 1);
      expect(Grade.f.points, 0);
    });

    test('parses letters case-insensitively and ignores padding', () {
      expect(Grade.fromLetter('A'), Grade.a);
      expect(Grade.fromLetter('a'), Grade.a);
      expect(Grade.fromLetter(' b '), Grade.b);
      expect(Grade.fromLetter('f'), Grade.f);
      expect(Grade.fromLetter('C'), Grade.c);
    });

    test('returns null for anything outside A–F', () {
      for (final raw in ['', ' ', 'G', 'H', '5', 'AB', 'A+', '1']) {
        expect(Grade.fromLetter(raw), isNull, reason: '"$raw"');
      }
    });
  });

  group('Course', () {
    test('quality points are credit units multiplied by grade points', () {
      expect(_course('CSC301', 3, Grade.a).qualityPoints, 15);
      expect(_course('MTH302', 2, Grade.b).qualityPoints, 8);
      expect(_course('GST101', 1, Grade.f).qualityPoints, 0);
      expect(_course('PHY201', 2.5, Grade.c).qualityPoints, 7.5);
      expect(_course('EEE305', 4, Grade.d).qualityPoints, 8);
    });
  });

  group('validateCourseCode', () {
    test('requires a non-blank code or name', () {
      expect(
        GpaCalculator.validateCourseCode(null),
        GpaCalculator.emptyCodeMessage,
      );
      expect(
        GpaCalculator.validateCourseCode(''),
        GpaCalculator.emptyCodeMessage,
      );
      expect(
        GpaCalculator.validateCourseCode('   '),
        'Enter a course code or course name.',
      );
      expect(GpaCalculator.validateCourseCode('CSC301'), isNull);
      expect(GpaCalculator.validateCourseCode('  Data Structures '), isNull);
    });
  });

  group('validateCreditUnits', () {
    test('requires a value', () {
      expect(GpaCalculator.validateCreditUnits(null), 'Enter a credit unit.');
      expect(GpaCalculator.validateCreditUnits(''), 'Enter a credit unit.');
      expect(GpaCalculator.validateCreditUnits('  '), 'Enter a credit unit.');
    });

    test('rejects non-numeric text', () {
      for (final raw in ['abc', '3 units', '2,5', '--3']) {
        expect(
          GpaCalculator.validateCreditUnits(raw),
          'Enter a valid number for credit units.',
          reason: '"$raw"',
        );
      }
    });

    test('rejects NaN and infinities', () {
      for (final raw in ['NaN', 'Infinity', '-Infinity']) {
        expect(
          GpaCalculator.validateCreditUnits(raw),
          'Enter a finite credit unit.',
          reason: raw,
        );
      }
    });

    test('rejects negative, zero and over-limit credit units', () {
      expect(
        GpaCalculator.validateCreditUnits('-2'),
        'Credit units cannot be negative.',
      );
      expect(
        GpaCalculator.validateCreditUnits('-0.5'),
        'Credit units cannot be negative.',
      );
      expect(
        GpaCalculator.validateCreditUnits('0'),
        'Credit units must be greater than zero.',
      );
      expect(
        GpaCalculator.validateCreditUnits('0.0'),
        'Credit units must be greater than zero.',
      );
      expect(
        GpaCalculator.validateCreditUnits('101'),
        'Credit units cannot exceed 100.',
      );
      expect(
        GpaCalculator.validateCreditUnits('100.5'),
        'Credit units cannot exceed 100.',
      );
    });

    test('accepts whole and decimal credit units up to 100', () {
      for (final raw in ['1', '2', '3', '6', '2.5', ' 4 ', '100', '100.0']) {
        expect(GpaCalculator.validateCreditUnits(raw), isNull, reason: raw);
      }
    });
  });

  group('validateGrade', () {
    test('requires a grade selection', () {
      expect(GpaCalculator.validateGrade(null), 'Select a grade.');
      for (final grade in Grade.values) {
        expect(GpaCalculator.validateGrade(grade), isNull);
      }
    });
  });

  group('isCourseValid', () {
    test('accepts valid courses including a failing grade', () {
      expect(
        GpaCalculator.isCourseValid(_course('CSC301', 3, Grade.a)),
        isTrue,
      );
      expect(
        GpaCalculator.isCourseValid(_course('CSC301', 100, Grade.f)),
        isTrue,
      );
      expect(
        GpaCalculator.isCourseValid(_course('CSC301', 0.5, Grade.e)),
        isTrue,
      );
    });

    test('rejects blank codes and unusable credit units', () {
      expect(GpaCalculator.isCourseValid(_course('', 3, Grade.a)), isFalse);
      expect(GpaCalculator.isCourseValid(_course('   ', 3, Grade.a)), isFalse);
      expect(
        GpaCalculator.isCourseValid(_course('CSC301', 0, Grade.a)),
        isFalse,
      );
      expect(
        GpaCalculator.isCourseValid(_course('CSC301', -1, Grade.a)),
        isFalse,
      );
      expect(
        GpaCalculator.isCourseValid(_course('CSC301', 100.1, Grade.a)),
        isFalse,
      );
      expect(
        GpaCalculator.isCourseValid(_course('CSC301', double.nan, Grade.a)),
        isFalse,
      );
      expect(
        GpaCalculator.isCourseValid(
          _course('CSC301', double.infinity, Grade.a),
        ),
        isFalse,
      );
    });
  });

  group('summarize', () {
    test('returns the canonical empty summary when there are no courses', () {
      final summary = GpaCalculator.summarize(const []);
      expect(summary.hasCourses, isFalse);
      expect(summary.totalCourses, 0);
      expect(summary.totalCreditUnits, 0);
      expect(summary.totalQualityPoints, 0);
      expect(summary.gpa, isNull);
      expect(identical(summary, GpaSummary.empty), isTrue);
    });

    test('ignores nothing when a course list is empty', () {
      expect(GpaCalculator.summarize(<Course>[]).hasCourses, isFalse);
    });

    test('a single A in a 3-unit course gives a 5.00 GPA', () {
      final summary = GpaCalculator.summarize([_course('CSC301', 3, Grade.a)]);
      expect(summary.hasCourses, isTrue);
      expect(summary.totalCourses, 1);
      expect(summary.totalCreditUnits, 3);
      expect(summary.totalQualityPoints, 15);
      expect(summary.gpa, 5.0);
    });

    test('CSC301 (3 units, A) + MTH302 (2 units, B) gives 4.60', () {
      final summary = GpaCalculator.summarize([
        _course('CSC301', 3, Grade.a),
        _course('MTH302', 2, Grade.b),
      ]);
      expect(summary.totalCourses, 2);
      expect(summary.totalCreditUnits, 5);
      expect(summary.totalQualityPoints, 23);
      expect(summary.gpa, closeTo(4.6, 1e-12));
    });

    test('all F grades give 0.00 but still count as a calculated GPA', () {
      final summary = GpaCalculator.summarize([
        _course('CSC301', 3, Grade.f),
        _course('MTH302', 2, Grade.f),
      ]);
      expect(summary.hasCourses, isTrue);
      expect(summary.totalCourses, 2);
      expect(summary.totalQualityPoints, 0);
      expect(summary.gpa, 0.0);
    });

    test('every grade point on the scale contributes correctly', () {
      final summary = GpaCalculator.summarize([
        _course('A', 1, Grade.a),
        _course('B', 1, Grade.b),
        _course('C', 1, Grade.c),
        _course('D', 1, Grade.d),
        _course('E', 1, Grade.e),
        _course('F', 1, Grade.f),
      ]);
      expect(summary.totalCreditUnits, 6);
      expect(summary.totalQualityPoints, 15);
      expect(summary.gpa, 2.5);
      expect(summary.totalCourses, 6);
    });

    test('handles decimal credit units', () {
      final summary = GpaCalculator.summarize([
        _course('CSC301', 2.5, Grade.a),
        _course('MTH302', 1.5, Grade.d),
      ]);
      expect(summary.totalCreditUnits, 4);
      expect(summary.totalQualityPoints, 15.5);
      expect(summary.gpa, closeTo(3.875, 1e-12));
    });

    test('counts repeated course codes separately', () {
      final summary = GpaCalculator.summarize([
        _course('CSC301', 3, Grade.a),
        _course('CSC301', 3, Grade.a),
      ]);
      expect(summary.totalCourses, 2);
      expect(summary.totalCreditUnits, 6);
      expect(summary.totalQualityPoints, 30);
      expect(summary.gpa, 5.0);
    });

    test('is independent of the order of courses', () {
      final courses = [
        _course('CSC301', 3, Grade.a),
        _course('MTH302', 2, Grade.b),
        _course('GST101', 1, Grade.c),
        _course('PHY201', 4, Grade.e),
      ];
      final forward = GpaCalculator.summarize(courses);
      final reversed = GpaCalculator.summarize(courses.reversed);
      expect(reversed.totalCourses, forward.totalCourses);
      expect(reversed.totalCreditUnits, forward.totalCreditUnits);
      expect(reversed.totalQualityPoints, forward.totalQualityPoints);
      expect(reversed.gpa, forward.gpa);
      // (15 + 8 + 3 + 4) / 10 = 3.0
      expect(forward.gpa, closeTo(3.0, 1e-12));
    });

    test('stays within the 0.00–5.00 range for a full semester', () {
      final courses = [
        _course('CSC301', 3, Grade.a),
        _course('CSC305', 3, Grade.b),
        _course('MTH302', 2, Grade.a),
        _course('PHY201', 3, Grade.c),
        _course('GST101', 1, Grade.b),
      ];
      final summary = GpaCalculator.summarize(courses);
      // 15 + 12 + 10 + 9 + 4 = 50 quality points over 12 credit units.
      expect(summary.totalCreditUnits, 12);
      expect(summary.totalQualityPoints, 50);
      expect(summary.gpa, closeTo(50 / 12, 1e-12));
      expect(summary.gpa, inInclusiveRange(0, 5));
    });

    test('rejects invalid courses instead of producing a bogus GPA', () {
      expect(
        () => GpaCalculator.summarize([_course(' ', 3, Grade.a)]),
        throwsArgumentError,
      );
      expect(
        () => GpaCalculator.summarize([_course('CSC301', 0, Grade.a)]),
        throwsArgumentError,
      );
      expect(
        () => GpaCalculator.summarize([_course('CSC301', -3, Grade.a)]),
        throwsArgumentError,
      );
      expect(
        () => GpaCalculator.summarize([_course('CSC301', 101, Grade.a)]),
        throwsArgumentError,
      );
      expect(
        () => GpaCalculator.summarize([_course('CSC301', double.nan, Grade.a)]),
        throwsArgumentError,
      );
      expect(
        () => GpaCalculator.summarize([
          _course('CSC301', 3, Grade.a),
          _course('MTH302', double.infinity, Grade.b),
        ]),
        throwsArgumentError,
      );
    });

    test('an invalid course is caught even when it would add zero points', () {
      expect(
        () => GpaCalculator.summarize([_course('CSC301', 0, Grade.f)]),
        throwsArgumentError,
      );
    });
  });

  test('GpaSummary.empty is a usable const sentinel', () {
    const empty = GpaSummary.empty;
    expect(empty.hasCourses, isFalse);
    expect(empty.gpa, isNull);
    expect(empty.totalCreditUnits, 0);
    expect(empty.totalQualityPoints, 0);
    expect(empty.totalCourses, 0);
  });

  test('the ArgumentError matcher helper is wired up', () {
    expect(
      () => GpaCalculator.summarize([_course('', 1, Grade.a)]),
      _throwsArgumentError(),
    );
  });
}
