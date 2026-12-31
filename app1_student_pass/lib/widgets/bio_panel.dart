import 'package:material_ui/material_ui.dart';

import '../design/palette.dart';
import '../design/pass_theme.dart';
import '../domain/student_profile.dart';
import 'pass_section.dart';

/// "About Joe" panel showing the short biography next to a serif quote mark.
class BioPanel extends StatelessWidget {
  const BioPanel({super.key, required this.profile});

  static const Key panelKey = Key('bioPanel');

  final StudentProfile profile;

  @override
  Widget build(BuildContext context) {
    final palette = PassPalette.of(context);
    final titleName = StudentProfile.isProvided(profile.preferredName)
        ? profile.preferredName.trim()
        : 'me';

    return PassSection(
      key: panelKey,
      icon: Icons.auto_stories_outlined,
      title: 'About $titleName',
      caption: 'Profile',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Text(
              '“',
              style: TextStyle(
                fontFamily: PassFonts.serif,
                fontSize: 48,
                height: 0.82,
                color: palette.gold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              profile.biography,
              style: TextStyle(
                fontFamily: PassFonts.sans,
                fontSize: 14.5,
                height: 1.7,
                fontWeight: FontWeight.w400,
                color: palette.inkSoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
