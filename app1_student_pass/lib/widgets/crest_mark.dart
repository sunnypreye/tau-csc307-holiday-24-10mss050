import 'package:material_ui/material_ui.dart';

import '../design/palette.dart';
import '../design/pass_theme.dart';

/// A compact typographic crest tile used as the Campus Pass brand mark.
///
/// It is purely presentational: "TAU" is the university's abbreviation and no
/// official seal or photographic logo is reproduced.
class CrestMark extends StatelessWidget {
  const CrestMark({super.key, this.size = 44, this.onDarkSurface = false});

  final double size;

  /// When `true`, renders a gold tile for use on the dark ID card.
  final bool onDarkSurface;

  @override
  Widget build(BuildContext context) {
    final palette = PassPalette.of(context);
    final background = onDarkSurface
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0C77A), Color(0xFFC9922E)],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF14705A), Color(0xFF0A3D30)],
          );
    final foreground = onDarkSurface
        ? const Color(0xFF07382C)
        : const Color(0xFFF5E4C3);

    return Semantics(
      label: 'Thomas Adewumi University crest',
      image: true,
      child: ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: background,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
              bottomLeft: Radius.circular(14),
              bottomRight: Radius.circular(5),
            ),
            border: Border.all(
              color: onDarkSurface
                  ? const Color(0xFFFFF3D6).withValues(alpha: 0.55)
                  : palette.gold.withValues(alpha: 0.75),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: palette.shadow,
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Text(
            'TAU',
            style: TextStyle(
              fontFamily: PassFonts.serif,
              fontSize: size * 0.31,
              height: 1,
              letterSpacing: -0.2,
              color: foreground,
            ),
          ),
        ),
      ),
    );
  }
}
