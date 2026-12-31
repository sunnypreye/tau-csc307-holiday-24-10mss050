import 'package:material_ui/material_ui.dart';

import '../../../design/calc_colors.dart';
import '../../../design/smart_theme.dart';
import '../../../models/course.dart';

/// Six compact grade buttons (A–F) laid out in a single responsive row.
///
/// Each button shows the letter and its grade point so the Nigerian five-point
/// scale is visible while choosing. Selection is exposed to assistive
/// technologies through [Semantics].
class GradePicker extends StatelessWidget {
  const GradePicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Grade? selected;
  final ValueChanged<Grade> onSelected;

  static Key optionKey(Grade grade) => Key('gradeOption-${grade.letter}');

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 5.0;
        final available =
            (constraints.maxWidth - spacing * (Grade.values.length - 1)) /
            Grade.values.length;
        final chipWidth = available.clamp(38.0, 52.0);

        return Wrap(
          spacing: spacing,
          runSpacing: 8,
          children: [
            for (final grade in Grade.values)
              _GradeChip(
                grade: grade,
                selected: grade == selected,
                width: chipWidth,
                onTap: () => onSelected(grade),
              ),
          ],
        );
      },
    );
  }
}

class _GradeChip extends StatelessWidget {
  const _GradeChip({
    required this.grade,
    required this.selected,
    required this.width,
    required this.onTap,
  });

  final Grade grade;
  final bool selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // The Semantics node carries a single concise label and exposes the tap
    // action itself; the visual letter and points are excluded so screen
    // readers do not repeat them.
    return Semantics(
      button: true,
      selected: selected,
      label: 'Grade ${grade.letter}, ${grade.points} grade points',
      onTap: onTap,
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: 52,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              key: GradePicker.optionKey(grade),
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: selected ? CalcColors.emerald : CalcColors.surfaceTint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? CalcColors.emerald : CalcColors.outline,
                    width: 1.2,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: CalcColors.emeraldDeep.withValues(
                              alpha: 0.22,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      grade.letter,
                      style: TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 16,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: selected ? CalcColors.onDark : CalcColors.ink,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${grade.points} ${grade.points == 1 ? 'pt' : 'pts'}',
                      style: TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 8.8,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? CalcColors.goldSoft
                            : CalcColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
