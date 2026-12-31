import 'package:material_ui/material_ui.dart';

import '../design/palette.dart';
import '../design/pass_theme.dart';
import '../domain/student_profile.dart';
import 'pass_section.dart';

/// Structured academic details. The Level row is omitted entirely unless a
/// level has been confirmed on [profile].
class AcademicPanel extends StatelessWidget {
  const AcademicPanel({super.key, required this.profile});

  static const Key panelKey = Key('academicPanel');
  static const Key levelRowKey = Key('academicLevelRow');
  static const Key departmentRowKey = Key('academicDepartmentRow');
  static const Key courseRowKey = Key('academicCourseRow');
  static const Key universityRowKey = Key('academicUniversityRow');

  final StudentProfile profile;

  @override
  Widget build(BuildContext context) {
    final rows = <({Key key, String label, String value})>[
      (key: departmentRowKey, label: 'Department', value: profile.department),
      if (profile.hasLevel)
        (key: levelRowKey, label: 'Level', value: profile.level.trim()),
      (key: courseRowKey, label: 'Course', value: profile.course),
      (key: universityRowKey, label: 'University', value: profile.institution),
    ];

    return PassSection(
      key: panelKey,
      icon: Icons.school_outlined,
      title: 'Academic record',
      caption: 'Enrollment details',
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            _AcademicRow(
              key: rows[index].key,
              label: rows[index].label,
              value: rows[index].value,
            ),
            if (index != rows.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}

class _AcademicRow extends StatelessWidget {
  const _AcademicRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = PassPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: palette.gold,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: PassFonts.sans,
                fontSize: 11.5,
                height: 1.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
                color: palette.inkMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: PassFonts.sans,
                fontSize: 13.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
