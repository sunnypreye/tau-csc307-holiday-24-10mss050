import 'package:material_ui/material_ui.dart';

import '../../design/calc_colors.dart';
import '../../design/smart_theme.dart';
import '../../logic/gpa_calculator.dart';
import '../../models/course.dart';
import '../../widgets/page_heading.dart';
import '../../widgets/surface_card.dart';
import 'widgets/course_tile.dart';
import 'widgets/gpa_summary_panel.dart';
import 'widgets/grade_picker.dart';

/// Quick CGPA Calculator tool.
///
/// Students add each course with its credit units and grade (A–F on the
/// Nigerian five-point scale). The GPA summary updates automatically on every
/// add, remove or clear. Courses live in this page's state, which the shell
/// keeps alive in an [IndexedStack] while switching tools.
class GpaPage extends StatefulWidget {
  const GpaPage({super.key});

  /// Below this content width the form, summary and list are stacked.
  static const double wideBreakpoint = 900;

  static const Key wideLayoutKey = Key('gpaWideLayout');
  static const Key stackedLayoutKey = Key('gpaStackedLayout');
  static const Key formCardKey = Key('gpaFormCard');
  static const Key codeFieldKey = Key('courseCodeField');
  static const Key creditFieldKey = Key('creditUnitsField');
  static const Key gradeErrorKey = Key('gradeErrorText');
  static const Key addButtonKey = Key('addCourseButton');
  static const Key clearAllButtonKey = Key('clearAllCoursesButton');
  static const Key emptyCoursesKey = Key('coursesEmptyState');
  static const Key courseListKey = Key('coursesList');
  static const Key courseCountKey = Key('courseCountBadge');

  @override
  State<GpaPage> createState() => _GpaPageState();
}

class _GpaPageState extends State<GpaPage> {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _creditController = TextEditingController();
  final List<Course> _courses = <Course>[];

  Grade? _selectedGrade;
  String? _codeError;
  String? _creditError;
  String? _gradeError;

  // Set to true once the first validation message has been shown for a field.
  // From then on that field is re-validated on every change so a message can
  // never go stale (clearing as soon as the value is valid, and returning if
  // it becomes invalid again).
  bool _codeLiveValidation = false;
  bool _creditLiveValidation = false;

  @override
  void dispose() {
    _codeController.dispose();
    _creditController.dispose();
    super.dispose();
  }

  void _onCodeChanged(String value) {
    setState(() {
      // Validate live only after the first message has been shown, so the
      // form never scolds a student who has not finished typing yet.
      if (_codeLiveValidation) {
        _codeError = GpaCalculator.validateCourseCode(value);
      }
    });
  }

  void _onCreditChanged(String value) {
    setState(() {
      if (_creditLiveValidation) {
        _creditError = GpaCalculator.validateCreditUnits(value);
      }
    });
  }

  void _onGradeSelected(Grade grade) {
    setState(() {
      _selectedGrade = grade;
      _gradeError = null;
    });
  }

  void _addCourse() {
    final codeError = GpaCalculator.validateCourseCode(_codeController.text);
    final creditError = GpaCalculator.validateCreditUnits(
      _creditController.text,
    );
    final gradeError = GpaCalculator.validateGrade(_selectedGrade);

    setState(() {
      _codeError = codeError;
      _creditError = creditError;
      _gradeError = gradeError;
      _codeLiveValidation = true;
      _creditLiveValidation = true;

      if (codeError == null && creditError == null && gradeError == null) {
        final credit = double.parse(_creditController.text.trim());
        setState(() {
          _courses.add(
            Course(
              code: _codeController.text.trim(),
              creditUnits: credit,
              grade: _selectedGrade!,
            ),
          );
          _codeController.clear();
          _creditController.clear();
          _selectedGrade = null;
          _codeError = null;
          _creditError = null;
          _gradeError = null;
          _codeLiveValidation = false;
          _creditLiveValidation = false;
        });
      }
    });
  }

  void _removeCourse(int index) {
    if (index < 0 || index >= _courses.length) {
      return;
    }
    setState(() => _courses.removeAt(index));
  }

  void _clearAll() {
    if (_courses.isEmpty) {
      return;
    }
    setState(_courses.clear);
  }

  @override
  Widget build(BuildContext context) {
    final summary = GpaCalculator.summarize(_courses);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = width < 380
            ? 14.0
            : width < 700
            ? 20.0
            : width < 1100
            ? 32.0
            : 40.0;

        final form = _CourseFormCard(
          codeController: _codeController,
          creditController: _creditController,
          codeError: _codeError,
          creditError: _creditError,
          gradeError: _gradeError,
          selectedGrade: _selectedGrade,
          onCodeChanged: _onCodeChanged,
          onCreditChanged: _onCreditChanged,
          onGradeSelected: _onGradeSelected,
          onAdd: _addCourse,
        );

        final summaryPanel = GpaSummaryPanel(summary: summary);

        final courseList = _CourseList(
          courses: _courses,
          onRemove: _removeCourse,
          onClearAll: _clearAll,
        );

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 44),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PageHeading(
                    eyebrow: 'QUICK CGPA CALCULATOR',
                    title: 'Know where your GPA stands',
                    subtitle:
                        'Add each course with its credit units and grade. '
                        'SmartCalc applies the Nigerian five-point scale and '
                        'updates your GPA automatically.',
                  ),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, inner) {
                      if (inner.maxWidth >= GpaPage.wideBreakpoint) {
                        return Row(
                          key: GpaPage.wideLayoutKey,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  form,
                                  const SizedBox(height: 18),
                                  courseList,
                                ],
                              ),
                            ),
                            const SizedBox(width: 26),
                            Expanded(flex: 5, child: summaryPanel),
                          ],
                        );
                      }
                      return Column(
                        key: GpaPage.stackedLayoutKey,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          form,
                          const SizedBox(height: 16),
                          summaryPanel,
                          const SizedBox(height: 18),
                          courseList,
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CourseFormCard extends StatelessWidget {
  const _CourseFormCard({
    required this.codeController,
    required this.creditController,
    required this.codeError,
    required this.creditError,
    required this.gradeError,
    required this.selectedGrade,
    required this.onCodeChanged,
    required this.onCreditChanged,
    required this.onGradeSelected,
    required this.onAdd,
  });

  final TextEditingController codeController;
  final TextEditingController creditController;
  final String? codeError;
  final String? creditError;
  final String? gradeError;
  final Grade? selectedGrade;
  final ValueChanged<String> onCodeChanged;
  final ValueChanged<String> onCreditChanged;
  final ValueChanged<Grade> onGradeSelected;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      key: GpaPage.formCardKey,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: CalcColors.goldSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.add_task_rounded,
                  size: 18,
                  color: CalcColors.emeraldDeep,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add a course',
                      style: TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: CalcColors.ink,
                      ),
                    ),
                    Text(
                      'Credit units and grade are required.',
                      style: TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 11.5,
                        color: CalcColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const _FieldLabel('COURSE CODE OR NAME'),
          const SizedBox(height: 6),
          TextField(
            key: GpaPage.codeFieldKey,
            controller: codeController,
            onChanged: onCodeChanged,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            cursorColor: CalcColors.emerald,
            style: const TextStyle(
              fontFamily: CalcFonts.sans,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: CalcColors.ink,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. CSC301',
              errorText: codeError,
              errorMaxLines: 2,
              prefixIcon: const Icon(
                Icons.menu_book_outlined,
                size: 18,
                color: CalcColors.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: 14),
          const _FieldLabel('CREDIT UNITS'),
          const SizedBox(height: 6),
          TextField(
            key: GpaPage.creditFieldKey,
            controller: creditController,
            onChanged: onCreditChanged,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            cursorColor: CalcColors.emerald,
            style: const TextStyle(
              fontFamily: CalcFonts.sans,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: CalcColors.ink,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. 3',
              errorText: creditError,
              errorMaxLines: 2,
              prefixIcon: const Icon(
                Icons.layers_outlined,
                size: 18,
                color: CalcColors.inkMuted,
              ),
              suffixText: 'units',
              suffixStyle: const TextStyle(
                fontFamily: CalcFonts.sans,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: CalcColors.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('GRADE'),
          const SizedBox(height: 8),
          GradePicker(selected: selectedGrade, onSelected: onGradeSelected),
          if (gradeError != null) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.error_outline_rounded,
                    size: 14,
                    color: CalcColors.error,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    gradeError!,
                    key: GpaPage.gradeErrorKey,
                    style: const TextStyle(
                      fontFamily: CalcFonts.sans,
                      fontSize: 11.5,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                      color: CalcColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            key: GpaPage.addButtonKey,
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text('Add course'),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: CalcFonts.sans,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: CalcColors.inkSoft,
      ),
    );
  }
}

class _CourseList extends StatelessWidget {
  const _CourseList({
    required this.courses,
    required this.onRemove,
    required this.onClearAll,
  });

  final List<Course> courses;
  final ValueChanged<int> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            // The title yields space (with an ellipsis) on narrow phones so
            // the count badge and Clear all action never overflow.
            Expanded(
              child: Row(
                children: [
                  const Flexible(
                    child: Text(
                      'Your courses',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: CalcColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: CalcColors.goldSoft,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      '${courses.length}',
                      key: GpaPage.courseCountKey,
                      style: const TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: CalcColors.emeraldDeep,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (courses.isNotEmpty)
              TextButton.icon(
                key: GpaPage.clearAllButtonKey,
                onPressed: onClearAll,
                icon: const Icon(Icons.delete_sweep_outlined, size: 17),
                label: const Text('Clear all'),
                style: TextButton.styleFrom(foregroundColor: CalcColors.coral),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (courses.isEmpty)
          const _EmptyCourses()
        else
          Column(
            key: GpaPage.courseListKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < courses.length; index++) ...[
                if (index > 0) const SizedBox(height: 10),
                CourseTile(
                  index: index,
                  course: courses[index],
                  onRemove: () => onRemove(index),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _EmptyCourses extends StatelessWidget {
  const _EmptyCourses();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: GpaPage.emptyCoursesKey,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: CalcColors.surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: CalcColors.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: CalcColors.emeraldTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.playlist_add_rounded,
              size: 22,
              color: CalcColors.emerald,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No courses yet',
                  style: TextStyle(
                    fontFamily: CalcFonts.sans,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: CalcColors.ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Courses you add will be listed here. Your GPA is only '
                  'shown once there is at least one course.',
                  style: TextStyle(
                    fontFamily: CalcFonts.sans,
                    fontSize: 11.5,
                    height: 1.5,
                    color: CalcColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
