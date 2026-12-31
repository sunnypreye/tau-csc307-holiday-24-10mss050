import 'package:material_ui/material_ui.dart';

import '../design/calc_colors.dart';
import '../design/smart_theme.dart';

/// Editorial page heading: gold dash, uppercase eyebrow, serif title and a
/// short supporting sentence.
class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 420;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 2,
                  decoration: BoxDecoration(
                    color: CalcColors.gold,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    eyebrow,
                    style: const TextStyle(
                      fontFamily: CalcFonts.sans,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.1,
                      color: CalcColors.emerald,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontFamily: CalcFonts.serif,
                fontSize: compact ? 30 : 38,
                height: 1.1,
                color: CalcColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: CalcFonts.sans,
                  fontSize: 13,
                  height: 1.6,
                  fontWeight: FontWeight.w400,
                  color: CalcColors.inkSoft,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
