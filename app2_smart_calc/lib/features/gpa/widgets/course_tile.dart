import 'package:material_ui/material_ui.dart';

import '../../../design/calc_colors.dart';
import '../../../design/smart_theme.dart';
import '../../../logic/number_text.dart';
import '../../../models/course.dart';

/// One saved course in the Quick CGPA Calculator list.
///
/// Shows the course code or name, its credit units, the chosen grade, the
/// grade point for that grade and the quality points it contributes. The
/// remove button is labelled with the course name for assistive technology.
class CourseTile extends StatelessWidget {
  const CourseTile({
    super.key,
    required this.index,
    required this.course,
    required this.onRemove,
  });

  /// Position of the course in the list, used to build stable widget keys.
  final int index;
  final Course course;
  final VoidCallback onRemove;

  static Key tileKey(int index) => Key('courseTile-$index');
  static Key removeKey(int index) => Key('removeCourse-$index');

  @override
  Widget build(BuildContext context) {
    final meta =
        '${NumberText.creditUnits(course.creditUnits)}  ·  '
        'Grade ${course.grade.letter}  ·  '
        '${course.grade.points} ${course.grade.points == 1 ? 'point' : 'points'}';

    return Container(
      key: tileKey(index),
      decoration: BoxDecoration(
        color: CalcColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CalcColors.outline),
        boxShadow: [
          BoxShadow(
            color: CalcColors.emeraldDeep.withValues(alpha: 0.05),
            blurRadius: 18,
            spreadRadius: -8,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: CalcColors.emeraldTint,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: CalcColors.emerald.withValues(alpha: 0.18),
              ),
            ),
            child: Text(
              course.grade.letter,
              style: const TextStyle(
                fontFamily: CalcFonts.serif,
                fontSize: 20,
                height: 1,
                color: CalcColors.emeraldDeep,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  course.code,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: CalcFonts.sans,
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                    color: CalcColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  meta,
                  style: const TextStyle(
                    fontFamily: CalcFonts.sans,
                    fontSize: 10.8,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                    color: CalcColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  NumberText.qualityPoints(course.qualityPoints),
                  style: const TextStyle(
                    fontFamily: CalcFonts.sans,
                    fontSize: 10.8,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                    color: CalcColors.emerald,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 2),
          // The outer Semantics node provides a clear accessible name and tap
          // action; the inner IconButton keeps the tooltip and pointer
          // handling but is hidden from the semantics tree to avoid repeats.
          Semantics(
            button: true,
            label: 'Remove ${course.code}',
            onTap: onRemove,
            child: ExcludeSemantics(
              child: IconButton(
                key: removeKey(index),
                onPressed: onRemove,
                tooltip: 'Remove ${course.code}',
                icon: const Icon(Icons.delete_outline_rounded, size: 19),
                style: IconButton.styleFrom(
                  foregroundColor: CalcColors.inkMuted,
                  minimumSize: const Size(38, 38),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
