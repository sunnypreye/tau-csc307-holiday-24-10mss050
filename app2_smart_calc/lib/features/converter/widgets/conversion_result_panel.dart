import 'package:material_ui/material_ui.dart';

import '../../../design/calc_colors.dart';
import '../../../design/smart_theme.dart';
import '../../../models/conversion_result.dart';

/// Dark emerald result panel for the Unit Converter.
///
/// It has three honest states: a prompt before anything is typed, an error
/// state when the input is invalid, and the converted result once the value
/// is valid.
class ConversionResultPanel extends StatelessWidget {
  const ConversionResultPanel({
    super.key,
    required this.result,
    required this.errorMessage,
  });

  static const Key panelKey = Key('conversionResultPanel');
  static const Key valueKey = Key('resultValueText');
  static const Key equationKey = Key('resultEquationText');
  static const Key referenceKey = Key('resultReferenceText');
  static const Key placeholderKey = Key('resultPlaceholder');
  static const Key errorKey = Key('resultErrorState');

  /// The latest valid conversion, or `null` when there is nothing to show.
  final ConversionResult? result;

  /// Validation message for the current input, or `null` when valid/empty.
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final hasError = errorMessage != null;
    // The unit arrow is drawn as an icon: the bundled Poppins font has no
    // U+2192 arrow glyph, so a text arrow would render as a tofu box on web.
    final pillLabel = hasError ? 'CHECK INPUT' : 'LIVE';
    const pillStyle = TextStyle(
      fontFamily: CalcFonts.sans,
      fontSize: 9.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.8,
      color: CalcColors.onDarkMuted,
    );

    return Container(
      key: panelKey,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: CalcColors.emeraldGradient,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: CalcColors.gold.withValues(alpha: 0.36),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: CalcColors.emeraldDeep.withValues(alpha: 0.28),
            blurRadius: 32,
            spreadRadius: -10,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ResultOrnamentPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: CalcColors.goldSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.calculate_outlined,
                        size: 16,
                        color: CalcColors.emeraldDeep,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'RESULT',
                        style: TextStyle(
                          fontFamily: CalcFonts.sans,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.0,
                          color: CalcColors.goldSoft,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: hasError || result == null
                          ? Text(pillLabel, style: pillStyle)
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(result!.from.symbol, style: pillStyle),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 4),
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 11,
                                    color: CalcColors.onDarkMuted,
                                  ),
                                ),
                                Text(result!.to.symbol, style: pillStyle),
                              ],
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (hasError)
                  _ErrorContent(message: errorMessage!)
                else if (result == null)
                  const _PlaceholderContent()
                else
                  _ResultContent(result: result!),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderContent extends StatelessWidget {
  const _PlaceholderContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ConversionResultPanel.placeholderKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: const Icon(
            Icons.bolt_rounded,
            size: 25,
            color: CalcColors.goldSoft,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Ready when you are',
          style: TextStyle(
            fontFamily: CalcFonts.serif,
            fontSize: 28,
            height: 1.1,
            color: CalcColors.onDark,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Type a value and the conversion appears here instantly.',
          style: TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 12.5,
            height: 1.6,
            color: CalcColors.onDarkMuted,
          ),
        ),
      ],
    );
  }
}

class _ErrorContent extends StatelessWidget {
  const _ErrorContent({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: ConversionResultPanel.errorKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: CalcColors.coral.withValues(alpha: 0.28),
            shape: BoxShape.circle,
            border: Border.all(
              color: CalcColors.goldSoft.withValues(alpha: 0.35),
            ),
          ),
          child: const Icon(
            Icons.priority_high_rounded,
            size: 25,
            color: CalcColors.goldSoft,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Couldn't convert that",
          style: TextStyle(
            fontFamily: CalcFonts.serif,
            fontSize: 28,
            height: 1.1,
            color: CalcColors.onDark,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Fix the highlighted value and the result will update instantly.',
          style: TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 12.5,
            height: 1.6,
            color: CalcColors.onDarkMuted,
          ),
        ),
      ],
    );
  }
}

class _ResultContent extends StatelessWidget {
  const _ResultContent({required this.result});

  final ConversionResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CONVERTED VALUE',
          style: TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: CalcColors.onDarkMuted,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            result.outputWithSymbol,
            key: ConversionResultPanel.valueKey,
            style: const TextStyle(
              fontFamily: CalcFonts.serif,
              fontSize: 48,
              height: 1.05,
              color: CalcColors.onDark,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.11)),
          ),
          child: Text(
            result.equation,
            key: ConversionResultPanel.equationKey,
            style: const TextStyle(
              fontFamily: CalcFonts.sans,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
              color: CalcColors.onDark,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(
                Icons.functions_rounded,
                size: 15,
                color: CalcColors.goldSoft,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                result.referenceLine,
                key: ConversionResultPanel.referenceKey,
                style: const TextStyle(
                  fontFamily: CalcFonts.sans,
                  fontSize: 12,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: CalcColors.onDarkMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
        const SizedBox(height: 12),
        const Row(
          children: [
            Icon(
              Icons.straighten_rounded,
              size: 14,
              color: CalcColors.onDarkMuted,
            ),
            SizedBox(width: 6),
            Expanded(
              child: Text(
                'Results are rounded to at most 6 decimal places.',
                style: TextStyle(
                  fontFamily: CalcFonts.sans,
                  fontSize: 11,
                  height: 1.45,
                  color: CalcColors.onDarkMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Decorative concentric arcs and glow for the result panel.
class _ResultOrnamentPainter extends CustomPainter {
  const _ResultOrnamentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader =
          const RadialGradient(colors: [Color(0x33F0C77A), Color(0x00F0C77A)])
              .createShader(
                Rect.fromCircle(
                  center: Offset(size.width - 10, 10),
                  radius: size.width * 0.7,
                ),
              );
    canvas.drawRect(Offset.zero & size, glow);

    final center = Offset(size.width - 8, -4);
    for (var index = 0; index < 4; index++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = index == 0 ? 1.4 : 1.0
        ..color = const Color(0xFFF0C77A)
            .withValues(alpha: 0.18 - index * 0.035);
      canvas.drawCircle(center, 58.0 + index * 40, paint);
    }

    final corner = Offset(-8, size.height + 4);
    for (var index = 0; index < 3; index++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.05 - index * 0.012);
      canvas.drawCircle(corner, 66.0 + index * 44, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ResultOrnamentPainter oldDelegate) => false;
}
