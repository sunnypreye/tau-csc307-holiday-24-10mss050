import 'package:material_ui/material_ui.dart';

import '../../../design/calc_colors.dart';
import '../../../design/smart_theme.dart';
import '../../../logic/gpa_calculator.dart';
import '../../../logic/number_text.dart';
import 'gpa_ring.dart';

/// Dark emerald summary panel with the animated GPA ring and live totals.
///
/// With no courses the ring shows an em dash and the panel states clearly that
/// no GPA has been calculated yet. A 3-unit F course still produces a real
/// 0.00 GPA and is shown as such.
class GpaSummaryPanel extends StatelessWidget {
  const GpaSummaryPanel({super.key, required this.summary});

  static const Key panelKey = Key('gpaSummaryPanel');
  static const Key emptyStateKey = Key('gpaEmptyState');
  static const Key filledStateKey = Key('gpaFilledState');
  static const Key totalCoursesKey = Key('totalCoursesText');
  static const Key totalCreditUnitsKey = Key('totalCreditUnitsText');
  static const Key totalQualityPointsKey = Key('totalQualityPointsText');
  static const Key noteKey = Key('gpaScopeNote');

  final GpaSummary summary;

  @override
  Widget build(BuildContext context) {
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
              child: CustomPaint(painter: _SummaryOrnamentPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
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
                        Icons.insights_rounded,
                        size: 16,
                        color: CalcColors.emeraldDeep,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Expanded(
                      child: Text(
                        'GPA SUMMARY',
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
                      child: const Text(
                        '5.00 SCALE',
                        style: TextStyle(
                          fontFamily: CalcFonts.sans,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: CalcColors.onDarkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final horizontal = constraints.maxWidth >= 430;
                    final ring = GpaRing(gpa: summary.gpa);
                    final copy = _SummaryCopy(summary: summary);

                    if (horizontal) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          ring,
                          const SizedBox(width: 20),
                          Expanded(child: copy),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(child: ring),
                        const SizedBox(height: 14),
                        copy,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Stat(
                          label: 'COURSES',
                          value: '${summary.totalCourses}',
                          valueKey: totalCoursesKey,
                        ),
                      ),
                      const _StatDivider(),
                      Expanded(
                        child: _Stat(
                          label: 'CREDIT UNITS',
                          value: NumberText.format(summary.totalCreditUnits),
                          valueKey: totalCreditUnitsKey,
                        ),
                      ),
                      const _StatDivider(),
                      Expanded(
                        child: _Stat(
                          label: 'QUALITY PTS',
                          value: NumberText.format(summary.totalQualityPoints),
                          valueKey: totalQualityPointsKey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.info_outline_rounded,
                        size: 13,
                        color: CalcColors.onDarkMuted,
                      ),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'GPA for the courses entered on this screen — not a '
                        'historical CGPA.',
                        key: noteKey,
                        style: TextStyle(
                          fontFamily: CalcFonts.sans,
                          fontSize: 10.8,
                          height: 1.45,
                          color: CalcColors.onDarkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCopy extends StatelessWidget {
  const _SummaryCopy({required this.summary});

  final GpaSummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: summary.hasCourses
          ? GpaSummaryPanel.filledStateKey
          : GpaSummaryPanel.emptyStateKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          summary.hasCourses ? 'Semester GPA' : 'No GPA yet',
          style: const TextStyle(
            fontFamily: CalcFonts.serif,
            fontSize: 23,
            height: 1.15,
            color: CalcColors.onDark,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          summary.hasCourses
              ? 'Your grade point average for the courses entered on this '
                    'screen, calculated as quality points ÷ credit units.'
              : 'Add your first course and your GPA will appear here '
                    'automatically.',
          style: const TextStyle(
            fontFamily: CalcFonts.sans,
            fontSize: 12,
            height: 1.55,
            color: CalcColors.onDarkMuted,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: CalcFonts.sans,
              fontSize: 8.6,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: CalcColors.onDarkMuted,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              key: valueKey,
              style: const TextStyle(
                fontFamily: CalcFonts.serif,
                fontSize: 24,
                height: 1.05,
                color: CalcColors.onDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: Colors.white.withValues(alpha: 0.12),
    );
  }
}

/// Decorative arcs and warm glow behind the summary content.
class _SummaryOrnamentPainter extends CustomPainter {
  const _SummaryOrnamentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader =
          const RadialGradient(colors: [Color(0x33F0C77A), Color(0x00F0C77A)])
              .createShader(
                Rect.fromCircle(
                  center: Offset(size.width - 12, 8),
                  radius: size.width * 0.68,
                ),
              );
    canvas.drawRect(Offset.zero & size, glow);

    final center = Offset(size.width - 6, -4);
    for (var index = 0; index < 4; index++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = index == 0 ? 1.4 : 1.0
        ..color = const Color(0xFFF0C77A)
            .withValues(alpha: 0.17 - index * 0.032);
      canvas.drawCircle(center, 56.0 + index * 40, paint);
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
  bool shouldRepaint(covariant _SummaryOrnamentPainter oldDelegate) => false;
}
