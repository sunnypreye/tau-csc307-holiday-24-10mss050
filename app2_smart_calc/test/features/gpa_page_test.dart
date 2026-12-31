import 'package:app2_smart_calc/features/gpa/gpa_page.dart';
import 'package:app2_smart_calc/features/gpa/widgets/course_tile.dart';
import 'package:app2_smart_calc/features/gpa/widgets/gpa_ring.dart';
import 'package:app2_smart_calc/features/gpa/widgets/gpa_summary_panel.dart';
import 'package:app2_smart_calc/features/gpa/widgets/grade_picker.dart';
import 'package:app2_smart_calc/models/course.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_calc.dart';

Future<void> _pumpGpaOnly(
  WidgetTester tester, {
  Size size = const Size(430, 932),
}) {
  return pumpCalcHome(tester, const Scaffold(body: GpaPage()), size: size);
}

Future<void> _openGpaOnPhone(WidgetTester tester) async {
  await pumpCalc(tester);
  await openGpa(tester);
}

Future<void> _fillForm(
  WidgetTester tester, {
  String? code,
  String? credit,
  Grade? grade,
}) async {
  if (code != null) {
    await tester.enterText(find.byKey(GpaPage.codeFieldKey), code);
  }
  if (credit != null) {
    await tester.enterText(find.byKey(GpaPage.creditFieldKey), credit);
  }
  await tester.pumpAndSettle();
  if (grade != null) {
    final chip = find.byKey(GradePicker.optionKey(grade));
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
  }
}

Future<void> _tapAdd(WidgetTester tester) async {
  final button = find.byKey(GpaPage.addButtonKey);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _addCourse(
  WidgetTester tester, {
  required String code,
  required String credit,
  required Grade grade,
}) async {
  await _fillForm(tester, code: code, credit: credit, grade: grade);
  await _tapAdd(tester);
}

String? _fieldError(WidgetTester tester, Key key) {
  return tester.widget<TextField>(find.byKey(key)).decoration?.errorText;
}

String _fieldText(WidgetTester tester, Key key) {
  return tester.widget<TextField>(find.byKey(key)).controller?.text ?? '';
}

String? _summaryText(WidgetTester tester, Key key) {
  final finder = find.byKey(key);
  if (finder.evaluate().isEmpty) {
    return null;
  }
  return tester.widget<Text>(finder).data;
}

Future<void> _tapRemove(WidgetTester tester, int index) async {
  final button = find.byKey(CourseTile.removeKey(index));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _tapClearAll(WidgetTester tester) async {
  final button = find.byKey(GpaPage.clearAllButtonKey);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  group('Quick CGPA Calculator — empty state', () {
    testWidgets('opens with no GPA, no fake 0.00 and no courses', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);

      expect(find.text('QUICK CGPA CALCULATOR'), findsOneWidget);
      expect(find.text('Know where your GPA stands'), findsOneWidget);
      expect(find.byKey(GpaPage.formCardKey), findsOneWidget);

      // Empty-state summary: em dash, never 0.00.
      expect(find.byKey(GpaSummaryPanel.emptyStateKey), findsOneWidget);
      expect(find.byKey(GpaSummaryPanel.filledStateKey), findsNothing);
      expect(find.byKey(GpaRing.placeholderKey), findsOneWidget);
      expect(find.byKey(GpaRing.valueKey), findsNothing);
      expect(find.text('No GPA yet'), findsOneWidget);
      expect(find.text('0.00'), findsNothing);
      expect(_summaryText(tester, GpaSummaryPanel.totalCoursesKey), '0');
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '0');
      expect(_summaryText(tester, GpaSummaryPanel.totalQualityPointsKey), '0');

      // Empty course list.
      expect(find.byKey(GpaPage.emptyCoursesKey), findsOneWidget);
      expect(find.text('No courses yet'), findsOneWidget);
      expect(find.byKey(GpaPage.courseListKey), findsNothing);
      expect(find.byKey(GpaPage.clearAllButtonKey), findsNothing);
      expect(_summaryText(tester, GpaPage.courseCountKey), '0');
      expect(find.byType(CourseTile), findsNothing);

      // The scale is explained up front.
      expect(
        find.text(
          'GPA for the courses entered on this screen — not a historical CGPA.',
        ),
        findsOneWidget,
      );
      expect(find.text('5.00 SCALE'), findsOneWidget);
    });
  });

  group('Quick CGPA Calculator — adding courses', () {
    testWidgets('CSC301 (3 units, A) gives a 5.00 GPA immediately', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);

      expect(find.byKey(GpaSummaryPanel.filledStateKey), findsOneWidget);
      expect(find.byKey(GpaSummaryPanel.emptyStateKey), findsNothing);
      expect(find.byKey(GpaRing.valueKey), findsOneWidget);
      expect(_summaryText(tester, GpaRing.valueKey), '5.00');
      expect(_summaryText(tester, GpaSummaryPanel.totalCoursesKey), '1');
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '3');
      expect(_summaryText(tester, GpaSummaryPanel.totalQualityPointsKey), '15');
      expect(find.text('Semester GPA'), findsOneWidget);

      // The course tile explains its contribution.
      expect(find.byType(CourseTile), findsOneWidget);
      expect(find.text('CSC301'), findsOneWidget);
      expect(
        find.text('3 credit units  ·  Grade A  ·  5 points'),
        findsOneWidget,
      );
      expect(find.text('15 quality points'), findsOneWidget);

      // List header now shows count and clear action.
      expect(_summaryText(tester, GpaPage.courseCountKey), '1');
      expect(find.byKey(GpaPage.clearAllButtonKey), findsOneWidget);
      expect(find.byKey(GpaPage.emptyCoursesKey), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('adding a course clears the form for the next one', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);

      expect(_fieldText(tester, GpaPage.codeFieldKey), isEmpty);
      expect(_fieldText(tester, GpaPage.creditFieldKey), isEmpty);
      expect(_fieldError(tester, GpaPage.codeFieldKey), isNull);
      expect(_fieldError(tester, GpaPage.creditFieldKey), isNull);
      expect(
        tester.widget<GradePicker>(find.byType(GradePicker)).selected,
        isNull,
      );
      expect(find.byKey(GpaPage.gradeErrorKey), findsNothing);

      // The form is ready for another course straight away.
      await _addCourse(tester, code: 'MTH302', credit: '2', grade: Grade.b);
      expect(find.byType(CourseTile), findsNWidgets(2));
    });

    testWidgets('CSC301 (A) + MTH302 (B) gives a GPA of 4.60', (tester) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);
      await _addCourse(tester, code: 'MTH302', credit: '2', grade: Grade.b);

      expect(_summaryText(tester, GpaRing.valueKey), '4.60');
      expect(find.text('4.60'), findsOneWidget);
      expect(_summaryText(tester, GpaSummaryPanel.totalCoursesKey), '2');
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '5');
      expect(_summaryText(tester, GpaSummaryPanel.totalQualityPointsKey), '23');

      expect(find.byType(CourseTile), findsNWidgets(2));
      expect(find.text('CSC301'), findsOneWidget);
      expect(find.text('MTH302'), findsOneWidget);
      expect(
        find.text('2 credit units  ·  Grade B  ·  4 points'),
        findsOneWidget,
      );
      expect(find.text('8 quality points'), findsOneWidget);
      expect(find.text('15 quality points'), findsOneWidget);
      expect(_summaryText(tester, GpaPage.courseCountKey), '2');
    });

    testWidgets('uses the whole A–F scale in one calculation', (tester) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'AAA101', credit: '1', grade: Grade.a);
      await _addCourse(tester, code: 'BBB102', credit: '1', grade: Grade.b);
      await _addCourse(tester, code: 'CCC103', credit: '1', grade: Grade.c);
      await _addCourse(tester, code: 'DDD104', credit: '1', grade: Grade.d);
      await _addCourse(tester, code: 'EEE105', credit: '1', grade: Grade.e);
      await _addCourse(tester, code: 'FFF106', credit: '1', grade: Grade.f);

      expect(find.byType(CourseTile), findsNWidgets(6));
      expect(_summaryText(tester, GpaSummaryPanel.totalCoursesKey), '6');
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '6');
      expect(_summaryText(tester, GpaSummaryPanel.totalQualityPointsKey), '15');
      expect(_summaryText(tester, GpaRing.valueKey), '2.50');
      expect(find.text('0 quality points'), findsOneWidget);
    });

    testWidgets('an all-F semester shows a real 0.00 GPA', (tester) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.f);

      expect(find.byKey(GpaSummaryPanel.filledStateKey), findsOneWidget);
      expect(find.byKey(GpaSummaryPanel.emptyStateKey), findsNothing);
      expect(_summaryText(tester, GpaRing.valueKey), '0.00');
      expect(find.text('No GPA yet'), findsNothing);
      expect(_summaryText(tester, GpaSummaryPanel.totalQualityPointsKey), '0');
    });

    testWidgets('accepts decimal credit units and trims the course name', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _addCourse(
        tester,
        code: '  PHY201 Lab  ',
        credit: '2.5',
        grade: Grade.c,
      );

      expect(find.text('PHY201 Lab'), findsOneWidget);
      expect(
        find.text('2.5 credit units  ·  Grade C  ·  3 points'),
        findsOneWidget,
      );
      expect(find.text('7.5 quality points'), findsOneWidget);
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '2.5');
      expect(
        _summaryText(tester, GpaSummaryPanel.totalQualityPointsKey),
        '7.5',
      );
      expect(_summaryText(tester, GpaRing.valueKey), '3.00');
    });

    testWidgets('accepts the 100-credit boundary value', (tester) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'PRJ400', credit: '100', grade: Grade.a);

      expect(find.byType(CourseTile), findsOneWidget);
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '100');
      expect(
        _summaryText(tester, GpaSummaryPanel.totalQualityPointsKey),
        '500',
      );
      expect(_summaryText(tester, GpaRing.valueKey), '5.00');
    });

    testWidgets('allows the same course code more than once', (tester) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.c);

      expect(find.byType(CourseTile), findsNWidgets(2));
      expect(_summaryText(tester, GpaSummaryPanel.totalCoursesKey), '2');
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '6');
      expect(_summaryText(tester, GpaSummaryPanel.totalQualityPointsKey), '24');
      expect(_summaryText(tester, GpaRing.valueKey), '4.00');

      await _tapRemove(tester, 0);
      expect(find.byType(CourseTile), findsOneWidget);
      expect(_summaryText(tester, GpaRing.valueKey), '3.00');
    });
  });

  group('Quick CGPA Calculator — removing courses', () {
    testWidgets('removing one of two courses recalculates the GPA', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);
      await _addCourse(tester, code: 'MTH302', credit: '2', grade: Grade.b);
      expect(_summaryText(tester, GpaRing.valueKey), '4.60');

      await _tapRemove(tester, 0);
      expect(find.text('CSC301'), findsNothing);
      expect(find.text('MTH302'), findsOneWidget);
      expect(_summaryText(tester, GpaRing.valueKey), '4.00');
      expect(_summaryText(tester, GpaSummaryPanel.totalCoursesKey), '1');
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '2');
      expect(_summaryText(tester, GpaSummaryPanel.totalQualityPointsKey), '8');
    });

    testWidgets('removing the last course returns to the empty state', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);
      expect(find.byKey(GpaSummaryPanel.filledStateKey), findsOneWidget);

      await _tapRemove(tester, 0);

      expect(find.byKey(GpaSummaryPanel.emptyStateKey), findsOneWidget);
      expect(find.byKey(GpaSummaryPanel.filledStateKey), findsNothing);
      expect(find.byKey(GpaRing.valueKey), findsNothing);
      expect(find.byKey(GpaRing.placeholderKey), findsOneWidget);
      expect(find.text('No GPA yet'), findsOneWidget);
      expect(find.text('0.00'), findsNothing);
      expect(find.byKey(GpaPage.emptyCoursesKey), findsOneWidget);
      expect(find.byKey(GpaPage.clearAllButtonKey), findsNothing);
      expect(_summaryText(tester, GpaPage.courseCountKey), '0');
      expect(_summaryText(tester, GpaSummaryPanel.totalCoursesKey), '0');
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '0');
      expect(_summaryText(tester, GpaSummaryPanel.totalQualityPointsKey), '0');
    });

    testWidgets('removing a middle course keeps the others intact', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'AAA101', credit: '1', grade: Grade.a);
      await _addCourse(tester, code: 'BBB102', credit: '1', grade: Grade.b);
      await _addCourse(tester, code: 'CCC103', credit: '1', grade: Grade.c);
      expect(_summaryText(tester, GpaRing.valueKey), '4.00');

      await _tapRemove(tester, 1);

      expect(find.text('AAA101'), findsOneWidget);
      expect(find.text('BBB102'), findsNothing);
      expect(find.text('CCC103'), findsOneWidget);
      expect(_summaryText(tester, GpaSummaryPanel.totalCoursesKey), '2');
      expect(_summaryText(tester, GpaRing.valueKey), '4.00');
    });

    testWidgets('Clear all empties the list and resets the summary', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);
      await _addCourse(tester, code: 'MTH302', credit: '2', grade: Grade.b);

      await _tapClearAll(tester);

      expect(find.byType(CourseTile), findsNothing);
      expect(find.byKey(GpaPage.emptyCoursesKey), findsOneWidget);
      expect(find.byKey(GpaPage.clearAllButtonKey), findsNothing);
      expect(find.byKey(GpaSummaryPanel.emptyStateKey), findsOneWidget);
      expect(find.byKey(GpaRing.valueKey), findsNothing);
      expect(find.text('No GPA yet'), findsOneWidget);
      expect(find.text('0.00'), findsNothing);
      expect(_summaryText(tester, GpaPage.courseCountKey), '0');

      // The calculator still works after clearing.
      await _addCourse(tester, code: 'GST101', credit: '1', grade: Grade.b);
      expect(_summaryText(tester, GpaRing.valueKey), '4.00');
    });
  });

  group('Quick CGPA Calculator — validation', () {
    testWidgets('submitting an empty form reports all three problems', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);

      await _tapAdd(tester);

      expect(
        _fieldError(tester, GpaPage.codeFieldKey),
        'Enter a course code or course name.',
      );
      expect(
        _fieldError(tester, GpaPage.creditFieldKey),
        'Enter a credit unit.',
      );
      expect(find.byKey(GpaPage.gradeErrorKey), findsOneWidget);
      expect(find.text('Select a grade.'), findsOneWidget);

      // Nothing was added and no bogus GPA appears.
      expect(find.byType(CourseTile), findsNothing);
      expect(find.byKey(GpaSummaryPanel.emptyStateKey), findsOneWidget);
      expect(find.byKey(GpaRing.valueKey), findsNothing);
      expect(find.text('Add a course'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('errors clear live as each field becomes valid', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _tapAdd(tester);
      expect(_fieldError(tester, GpaPage.codeFieldKey), isNotNull);
      expect(_fieldError(tester, GpaPage.creditFieldKey), isNotNull);
      expect(find.byKey(GpaPage.gradeErrorKey), findsOneWidget);

      await tester.enterText(find.byKey(GpaPage.codeFieldKey), 'CSC301');
      await tester.pumpAndSettle();
      expect(_fieldError(tester, GpaPage.codeFieldKey), isNull);
      expect(_fieldError(tester, GpaPage.creditFieldKey), isNotNull);
      expect(find.byKey(GpaPage.gradeErrorKey), findsOneWidget);

      await tester.enterText(find.byKey(GpaPage.creditFieldKey), '3');
      await tester.pumpAndSettle();
      expect(_fieldError(tester, GpaPage.creditFieldKey), isNull);
      expect(find.byKey(GpaPage.gradeErrorKey), findsOneWidget);

      await tester.enterText(find.byKey(GpaPage.creditFieldKey), '0');
      await tester.pumpAndSettle();
      expect(
        _fieldError(tester, GpaPage.creditFieldKey),
        'Credit units must be greater than zero.',
      );

      await tester.enterText(find.byKey(GpaPage.creditFieldKey), '3');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(GradePicker.optionKey(Grade.a)));
      await tester.pumpAndSettle();
      expect(find.byKey(GpaPage.gradeErrorKey), findsNothing);
      expect(find.text('Select a grade.'), findsNothing);
    });

    testWidgets('rejects whitespace-only course names', (tester) async {
      await _openGpaOnPhone(tester);
      await _fillForm(tester, code: '   ', credit: '3', grade: Grade.b);
      await _tapAdd(tester);

      expect(
        _fieldError(tester, GpaPage.codeFieldKey),
        'Enter a course code or course name.',
      );
      expect(find.byType(CourseTile), findsNothing);
    });

    testWidgets('rejects non-numeric credit units', (tester) async {
      await _openGpaOnPhone(tester);
      await _fillForm(tester, code: 'CSC301', credit: 'abc', grade: Grade.a);
      await _tapAdd(tester);

      expect(
        _fieldError(tester, GpaPage.creditFieldKey),
        'Enter a valid number for credit units.',
      );
      expect(find.byType(CourseTile), findsNothing);
      expect(find.byKey(GpaSummaryPanel.emptyStateKey), findsOneWidget);
    });

    testWidgets('rejects negative, zero and over-limit credit units', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);

      await _fillForm(tester, code: 'CSC301', credit: '-2', grade: Grade.a);
      await _tapAdd(tester);
      expect(
        _fieldError(tester, GpaPage.creditFieldKey),
        'Credit units cannot be negative.',
      );

      await _fillForm(tester, credit: '0', grade: Grade.a);
      await _tapAdd(tester);
      expect(
        _fieldError(tester, GpaPage.creditFieldKey),
        'Credit units must be greater than zero.',
      );

      await _fillForm(tester, credit: '101', grade: Grade.a);
      await _tapAdd(tester);
      expect(
        _fieldError(tester, GpaPage.creditFieldKey),
        'Credit units cannot exceed 100.',
      );

      await _fillForm(tester, credit: '100.5', grade: Grade.a);
      await _tapAdd(tester);
      expect(
        _fieldError(tester, GpaPage.creditFieldKey),
        'Credit units cannot exceed 100.',
      );

      expect(find.byType(CourseTile), findsNothing);
      expect(find.byKey(GpaSummaryPanel.emptyStateKey), findsOneWidget);
    });

    testWidgets('requires a grade even when code and credit are valid', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _fillForm(tester, code: 'CSC301', credit: '3');
      await _tapAdd(tester);

      expect(find.byKey(GpaPage.gradeErrorKey), findsOneWidget);
      expect(_fieldError(tester, GpaPage.codeFieldKey), isNull);
      expect(_fieldError(tester, GpaPage.creditFieldKey), isNull);
      expect(find.byType(CourseTile), findsNothing);
      expect(find.byKey(GpaRing.valueKey), findsNothing);
    });

    testWidgets('a failed submit keeps what the student already typed', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _fillForm(tester, code: 'CSC301', credit: '3', grade: Grade.b);
      // Break only the credit field, then submit.
      await tester.enterText(find.byKey(GpaPage.creditFieldKey), '');
      await tester.pumpAndSettle();
      await _tapAdd(tester);

      expect(find.byType(CourseTile), findsNothing);
      expect(
        _fieldError(tester, GpaPage.creditFieldKey),
        'Enter a credit unit.',
      );
      expect(_fieldText(tester, GpaPage.codeFieldKey), 'CSC301');
      expect(
        tester.widget<GradePicker>(find.byType(GradePicker)).selected,
        Grade.b,
      );

      // Fixing the credit and submitting again succeeds.
      await tester.enterText(find.byKey(GpaPage.creditFieldKey), '2');
      await tester.pumpAndSettle();
      await _tapAdd(tester);
      expect(find.byType(CourseTile), findsOneWidget);
      expect(_summaryText(tester, GpaRing.valueKey), '4.00');
    });

    testWidgets('no validation errors appear before the first submit', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);

      expect(_fieldError(tester, GpaPage.codeFieldKey), isNull);
      expect(_fieldError(tester, GpaPage.creditFieldKey), isNull);
      expect(find.byKey(GpaPage.gradeErrorKey), findsNothing);

      await tester.enterText(find.byKey(GpaPage.codeFieldKey), 'C');
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(GpaPage.codeFieldKey), '');
      await tester.pumpAndSettle();
      expect(_fieldError(tester, GpaPage.codeFieldKey), isNull);
      expect(find.byKey(GpaPage.gradeErrorKey), findsNothing);
    });
  });

  group('Quick CGPA Calculator — accessibility', () {
    testWidgets('grade chips expose their letter and grade point', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _openGpaOnPhone(tester);

      for (final grade in Grade.values) {
        expect(
          find.bySemanticsLabel(
            'Grade ${grade.letter}, ${grade.points} grade points',
          ),
          findsOneWidget,
        );
      }
      semantics.dispose();
    });

    testWidgets('remove buttons are labelled with the course name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);
      final remove = find.byKey(CourseTile.removeKey(0));
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();

      expect(find.byTooltip('Remove CSC301'), findsOneWidget);
      expect(find.bySemanticsLabel('Remove CSC301'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('Quick CGPA Calculator — state and layout', () {
    testWidgets('courses survive switching to Converter and back', (
      tester,
    ) async {
      await _openGpaOnPhone(tester);
      await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);
      await _addCourse(tester, code: 'MTH302', credit: '2', grade: Grade.b);
      expect(_summaryText(tester, GpaRing.valueKey), '4.60');

      await openConverter(tester);
      expect(find.text('Convert without the guesswork'), findsOneWidget);
      expect(find.text('CSC301'), findsNothing);

      await openGpa(tester);
      expect(find.text('CSC301'), findsOneWidget);
      expect(find.text('MTH302'), findsOneWidget);
      expect(_summaryText(tester, GpaRing.valueKey), '4.60');
      expect(_summaryText(tester, GpaSummaryPanel.totalCreditUnitsKey), '5');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a half-filled form also survives navigation', (tester) async {
      await _openGpaOnPhone(tester);
      await _fillForm(tester, code: 'CSC301', credit: '3', grade: Grade.b);

      await openConverter(tester);
      await openGpa(tester);

      expect(_fieldText(tester, GpaPage.codeFieldKey), 'CSC301');
      expect(_fieldText(tester, GpaPage.creditFieldKey), '3');
      expect(
        tester.widget<GradePicker>(find.byType(GradePicker)).selected,
        Grade.b,
      );
    });

    testWidgets('stacks form, summary and list on a phone', (tester) async {
      await _openGpaOnPhone(tester);

      expect(find.byKey(GpaPage.stackedLayoutKey), findsOneWidget);
      expect(find.byKey(GpaPage.wideLayoutKey), findsNothing);

      final form = tester.getRect(find.byKey(GpaPage.formCardKey));
      final summary = tester.getRect(find.byKey(GpaSummaryPanel.panelKey));
      final empty = tester.getRect(find.byKey(GpaPage.emptyCoursesKey));
      expect(summary.top, greaterThan(form.bottom));
      expect(empty.top, greaterThan(summary.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('uses two columns on a wide window inside the shell', (
      tester,
    ) async {
      await pumpCalc(tester, size: const Size(1280, 900));
      await openGpa(tester);

      expect(find.byKey(GpaPage.wideLayoutKey), findsOneWidget);
      expect(find.byKey(GpaPage.stackedLayoutKey), findsNothing);

      final form = tester.getRect(find.byKey(GpaPage.formCardKey));
      final summary = tester.getRect(find.byKey(GpaSummaryPanel.panelKey));
      expect(summary.left, greaterThan(form.right));
      expect(summary.top, closeTo(form.top, 0.01));
      expect(tester.takeException(), isNull);
    });

    testWidgets('switches layout exactly at 900 px of content width', (
      tester,
    ) async {
      // 32 px horizontal padding on each side in this width range.
      await _pumpGpaOnly(tester, size: const Size(964, 900));
      expect(find.byKey(GpaPage.wideLayoutKey), findsOneWidget);

      await _pumpGpaOnly(tester, size: const Size(963, 900));
      expect(find.byKey(GpaPage.stackedLayoutKey), findsOneWidget);
    });

    for (final entry in const <String, Size>{
      '320x568': Size(320, 568),
      '360x640': Size(360, 640),
      '375x812': Size(375, 812),
      '412x915': Size(412, 915),
      '834x1112': Size(834, 1112),
    }.entries) {
      testWidgets('calculates and removes without overflow at ${entry.key}', (
        tester,
      ) async {
        await _pumpGpaOnly(tester, size: entry.value);
        await _addCourse(tester, code: 'CSC301', credit: '3', grade: Grade.a);
        await _addCourse(tester, code: 'MTH302', credit: '2', grade: Grade.b);

        expect(_summaryText(tester, GpaRing.valueKey), '4.60');
        expect(tester.takeException(), isNull);

        // The summary and course list are reachable by scrolling.
        await tester.ensureVisible(find.byKey(GpaSummaryPanel.panelKey));
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byKey(GpaSummaryPanel.panelKey)).right,
          lessThanOrEqualTo(entry.value.width),
        );

        final remove = find.byKey(CourseTile.removeKey(0));
        await tester.ensureVisible(remove);
        await tester.pumpAndSettle();
        expect(remove.hitTestable(), findsOneWidget);
        await tester.tap(remove);
        await tester.pumpAndSettle();

        expect(find.byType(CourseTile), findsOneWidget);
        expect(_summaryText(tester, GpaRing.valueKey), '4.00');
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a long course name wraps without breaking the layout', (
      tester,
    ) async {
      await _pumpGpaOnly(tester, size: const Size(320, 568));
      await _addCourse(
        tester,
        code: 'TAU-CSC 307 Mobile App Development with Flutter (Practical)',
        credit: '3',
        grade: Grade.a,
      );

      expect(find.byType(CourseTile), findsOneWidget);
      expect(tester.takeException(), isNull);

      final awaitable = find.byKey(CourseTile.removeKey(0));
      await tester.ensureVisible(awaitable);
      await tester.pumpAndSettle();
      await tester.tap(awaitable);
      await tester.pumpAndSettle();
      expect(find.byType(CourseTile), findsNothing);
      expect(find.byKey(GpaSummaryPanel.emptyStateKey), findsOneWidget);
    });
  });
}
