import 'package:material_ui/material_ui.dart';

import '../design/palette.dart';
import '../domain/student_profile.dart';
import '../widgets/academic_panel.dart';
import '../widgets/bio_panel.dart';
import '../widgets/contact_panel.dart';
import '../widgets/pass_header.dart';
import '../widgets/student_id_card.dart';

/// Responsive Student Digital ID screen.
///
/// Phones get a single scrollable column: ID card, About, Academic record and
/// Contact. At [twoColumnBreakpoint] and wider the ID card moves to the left
/// while the three detail panels stack in a second column on the right.
class PassScreen extends StatelessWidget {
  const PassScreen({super.key, this.profile = StudentProfile.current});

  static const Key backgroundKey = Key('passBackground');
  static const Key twoColumnLayoutKey = Key('passTwoColumnLayout');
  static const Key singleColumnLayoutKey = Key('passSingleColumnLayout');
  static const double twoColumnBreakpoint = 920;

  /// The profile rendered by this screen. Defaults to the confirmed student.
  final StudentProfile profile;

  @override
  Widget build(BuildContext context) {
    final palette = PassPalette.of(context);

    return Scaffold(
      body: DecoratedBox(
        key: backgroundKey,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.background, palette.backgroundAlt],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _BackdropPainter(
                    emerald: palette.emerald,
                    gold: palette.gold,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final twoColumn = width >= twoColumnBreakpoint;
                  final horizontal = width < 380
                      ? 14.0
                      : width < 700
                      ? 22.0
                      : width < 1100
                      ? 36.0
                      : 48.0;

                  final Widget body;
                  if (twoColumn) {
                    body = Row(
                      key: twoColumnLayoutKey,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: StudentIdCard(profile: profile),
                        ),
                        SizedBox(width: width < 1040 ? 26 : 34),
                        Expanded(
                          flex: 6,
                          child: _DetailsColumn(profile: profile),
                        ),
                      ],
                    );
                  } else {
                    body = Column(
                      key: singleColumnLayoutKey,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StudentIdCard(profile: profile),
                        const SizedBox(height: 16),
                        _DetailsColumn(profile: profile),
                      ],
                    );
                  }

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      horizontal,
                      width < 380 ? 12 : 18,
                      horizontal,
                      36,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1180),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const PassHeader(),
                            SizedBox(height: width < 380 ? 18 : 26),
                            body,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsColumn extends StatelessWidget {
  const _DetailsColumn({required this.profile});

  final StudentProfile profile;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BioPanel(profile: profile),
        const SizedBox(height: 16),
        AcademicPanel(profile: profile),
        const SizedBox(height: 16),
        ContactPanel(profile: profile),
      ],
    );
  }
}

/// Soft ambient colour washes behind the page content.
class _BackdropPainter extends CustomPainter {
  const _BackdropPainter({required this.emerald, required this.gold});

  final Color emerald;
  final Color gold;

  void _glow(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    _glow(canvas, Offset(size.width * 0.92, 40), size.width * 0.42, emerald);
    _glow(
      canvas,
      Offset(size.width * 0.05, size.height * 0.92),
      size.width * 0.36,
      gold,
    );
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) =>
      oldDelegate.emerald != emerald || oldDelegate.gold != gold;
}
