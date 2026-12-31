import 'package:material_ui/material_ui.dart';

import '../design/calc_colors.dart';
import '../design/smart_theme.dart';

/// Typographic SmartCalc brand tile used in the side navigation and the mobile
/// brand bar.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: CalcColors.emeraldGradient,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(12),
            topRight: Radius.circular(12),
            bottomLeft: Radius.circular(12),
            bottomRight: Radius.circular(4),
          ),
          border: Border.all(
            color: CalcColors.gold.withValues(alpha: 0.7),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: CalcColors.emeraldDeep.withValues(alpha: 0.22),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Text(
          'S',
          style: TextStyle(
            fontFamily: CalcFonts.serif,
            fontSize: size * 0.58,
            height: 1,
            color: CalcColors.goldSoft,
          ),
        ),
      ),
    );
  }
}
