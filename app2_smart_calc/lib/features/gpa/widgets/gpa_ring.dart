import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../design/calc_colors.dart';
import '../../../design/smart_theme.dart';

/// Circular GPA gauge drawn with a custom painter.
///
/// The ring fills clockwise from the top in proportion to `gpa / 5.00`. When
/// [gpa] is `null` the track stays empty and an em dash is shown instead of a
/// misleading zero.
class GpaRing extends StatelessWidget {
  const GpaRing({super.key, required this.gpa, this.size = 132});

  static const Key valueKey = Key('gpaValueText');
  static const Key placeholderKey = Key('gpaPlaceholder');

  final double? gpa;
  final double size;

  @override
  Widget build(BuildContext context) {
    final clamped = gpa == null ? 0.0 : (gpa! / 5.0).clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: clamped),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return CustomPaint(
            painter: _GpaRingPainter(progress: progress),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (gpa != null)
                    Text(
                      gpa!.toStringAsFixed(2),
                      key: valueKey,
                      style: TextStyle(
                        fontFamily: CalcFonts.serif,
                        fontSize: size * 0.3,
                        height: 1.0,
                        color: CalcColors.onDark,
                      ),
                    )
                  else
                    Text(
                      '—',
                      key: placeholderKey,
                      style: TextStyle(
                        fontFamily: CalcFonts.serif,
                        fontSize: size * 0.34,
                        height: 1.0,
                        color: CalcColors.onDarkMuted,
                      ),
                    ),
                  const SizedBox(height: 2),
                  const Text(
                    'out of 5.00',
                    style: TextStyle(
                      fontFamily: CalcFonts.sans,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                      color: CalcColors.onDarkMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GpaRingPainter extends CustomPainter {
  const _GpaRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = Colors.white.withValues(alpha: 0.12);
    canvas.drawCircle(center, radius, track);

    if (progress <= 0) {
      return;
    }

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [Color(0xFFF5D79E), Color(0xFFE0AC4F), Color(0xFFC9922E)],
      ).createShader(rect);

    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, arc);
  }

  @override
  bool shouldRepaint(covariant _GpaRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
