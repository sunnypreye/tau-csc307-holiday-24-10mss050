import 'package:material_ui/material_ui.dart';

import '../design/palette.dart';
import '../design/pass_theme.dart';
import 'crest_mark.dart';
import 'theme_toggle.dart';

/// Top brand bar with the TAU crest, the app wordmark and the Day/Night toggle.
class PassHeader extends StatelessWidget {
  const PassHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = PassPalette.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        final crestSize = compact ? 38.0 : 44.0;

        return Row(
          children: [
            CrestMark(size: crestSize),
            SizedBox(width: compact ? 9 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'CAMPUS PASS',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: PassFonts.sans,
                      fontSize: compact ? 13.5 : 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: compact ? 1.5 : 2.1,
                      color: palette.ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'Student Digital ID',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: PassFonts.sans,
                      fontSize: compact ? 10.5 : 11.5,
                      fontWeight: FontWeight.w500,
                      color: palette.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: compact ? 6 : 8),
            const ThemeToggle(),
          ],
        );
      },
    );
  }
}
