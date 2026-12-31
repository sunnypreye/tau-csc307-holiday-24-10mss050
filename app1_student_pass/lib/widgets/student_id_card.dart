import 'package:material_ui/material_ui.dart';

import '../design/palette.dart';
import '../design/pass_theme.dart';
import '../domain/student_profile.dart';
import 'crest_mark.dart';

/// The dark emerald "Student Pass" card that carries the student's identity.
///
/// The card stays on a deep green gradient in both themes, like a physical ID
/// card, while its ornament, spacing and typography adapt to its own width so
/// it never overflows on small phones.
class StudentIdCard extends StatelessWidget {
  const StudentIdCard({super.key, required this.profile});

  /// Key of the card's outer container.
  static const Key cardKey = Key('studentIdCard');

  /// Key of the circular initials avatar.
  static const Key avatarKey = Key('studentIdAvatar');

  final StudentProfile profile;

  static const Color _onCard = Color(0xFFFFFBF2);
  static const Color _onCardMuted = Color(0xFFB9D2C7);
  static const Color _gold = Color(0xFFF0C77A);
  static const Color _goldSoft = Color(0xFFF5E4C3);

  @override
  Widget build(BuildContext context) {
    final palette = PassPalette.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 350;
        final horizontal = compact ? 20.0 : 26.0;

        return Container(
          key: cardKey,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F5B48), Color(0xFF083B2E), Color(0xFF04231B)],
              stops: [0.0, 0.56, 1.0],
            ),
            border: Border.all(
              color: _gold.withValues(alpha: 0.36),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: palette.shadow,
                blurRadius: 38,
                spreadRadius: -8,
                offset: const Offset(0, 22),
              ),
            ],
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _PassOrnamentPainter()),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  compact ? 20 : 24,
                  horizontal,
                  compact ? 20 : 26,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CardHeader(compact: compact),
                    SizedBox(height: compact ? 22 : 28),
                    _IdentityRow(profile: profile, compact: compact),
                    SizedBox(height: compact ? 18 : 22),
                    _MatricPlate(matricNumber: profile.matricNumber),
                    const SizedBox(height: 16),
                    const SizedBox(
                      height: 1,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _DashedRulePainter(color: Color(0x66F0D49A)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 24,
                      runSpacing: 12,
                      children: [
                        _CardFact(
                          icon: Icons.account_tree_outlined,
                          label: 'DEPARTMENT',
                          value: profile.department,
                        ),
                        if (profile.hasLevel)
                          _CardFact(
                            icon: Icons.layers_outlined,
                            label: 'LEVEL',
                            value: profile.level.trim(),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const _CardFact(
                      icon: Icons.menu_book_outlined,
                      label: 'COURSE',
                      value:
                          'TAU-CSC 307 — Mobile App Development with Flutter',
                      fullWidth: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CrestMark(size: compact ? 40 : 44, onDarkSurface: true),
        SizedBox(width: compact ? 10 : 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'THOMAS ADEWUMI UNIVERSITY',
                style: TextStyle(
                  fontFamily: PassFonts.sans,
                  fontSize: 9.5,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.15,
                  color: StudentIdCard._goldSoft,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Student Pass',
                style: TextStyle(
                  fontFamily: PassFonts.serif,
                  fontSize: compact ? 21 : 23,
                  height: 1.1,
                  color: StudentIdCard._onCard,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IdentityRow extends StatelessWidget {
  const _IdentityRow({required this.profile, required this.compact});

  final StudentProfile profile;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final avatarSize = compact ? 74.0 : 92.0;
    final showKnownAs =
        StudentProfile.isProvided(profile.preferredName) &&
        profile.preferredName.trim().toLowerCase() !=
            profile.fullName.trim().toLowerCase();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          label: 'Profile avatar with initials ${profile.initials}',
          image: true,
          container: true,
          child: ExcludeSemantics(
            child: Container(
              key: StudentIdCard.avatarKey,
              width: avatarSize,
              height: avatarSize,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF7DFAE), Color(0xFFC9922E)],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0A3D30),
                  border: Border.all(
                    color: const Color(0xFF07382C).withValues(alpha: 0.55),
                    width: 2,
                  ),
                ),
                child: Text(
                  profile.initials,
                  style: TextStyle(
                    fontFamily: PassFonts.serif,
                    fontSize: avatarSize * 0.37,
                    height: 1,
                    color: StudentIdCard._onCard,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: compact ? 14 : 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'STUDENT',
                style: TextStyle(
                  fontFamily: PassFonts.sans,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.2,
                  color: StudentIdCard._gold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                profile.fullName,
                style: TextStyle(
                  fontFamily: PassFonts.serif,
                  fontSize: compact ? 26 : 31,
                  height: 1.07,
                  color: StudentIdCard._onCard,
                ),
              ),
              if (showKnownAs) ...[
                const SizedBox(height: 4),
                Text(
                  'Known as ${profile.preferredName.trim()}',
                  style: const TextStyle(
                    fontFamily: PassFonts.sans,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: StudentIdCard._onCardMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MatricPlate extends StatelessWidget {
  const _MatricPlate({required this.matricNumber});

  final String matricNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFF0C77A).withValues(alpha: 0.32),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MATRICULATION NUMBER',
                  style: TextStyle(
                    fontFamily: PassFonts.sans,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.35,
                    color: StudentIdCard._onCardMuted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  matricNumber,
                  style: const TextStyle(
                    fontFamily: PassFonts.sans,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.3,
                    color: StudentIdCard._onCard,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF0C77A).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.badge_outlined,
              size: 19,
              color: StudentIdCard._gold,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardFact extends StatelessWidget {
  const _CardFact({
    required this.icon,
    required this.label,
    required this.value,
    this.fullWidth = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 15, color: StudentIdCard._gold),
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: PassFonts.sans,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.4,
                  color: StudentIdCard._onCardMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: PassFonts.sans,
                  fontSize: 13.5,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: StudentIdCard._onCard,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Decorative guilloche-style arcs and glow drawn behind the card content.
class _PassOrnamentPainter extends CustomPainter {
  const _PassOrnamentPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..shader =
          const RadialGradient(colors: [Color(0x33F0C77A), Color(0x00F0C77A)])
              .createShader(
                Rect.fromCircle(
                  center: Offset(size.width - 24, 28),
                  radius: size.width * 0.62,
                ),
              );
    canvas.drawRect(Offset.zero & size, glow);

    final arcCenter = Offset(size.width - 18, 22);
    for (var index = 0; index < 4; index++) {
      final radius = 62.0 + index * 42;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = index == 0 ? 1.4 : 1.0
        ..color = const Color(0xFFF0C77A)
            .withValues(alpha: 0.17 - index * 0.03);
      canvas.drawCircle(arcCenter, radius, paint);
    }

    final cornerCenter = Offset(-6, size.height + 4);
    for (var index = 0; index < 3; index++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.055 - index * 0.012);
      canvas.drawCircle(cornerCenter, 70.0 + index * 46, paint);
    }

    final diagonal = Paint()
      ..color = const Color(0xFFF0C77A).withValues(alpha: 0.05)
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.62, -24),
      Offset(size.width * 1.08, size.height * 0.26),
      diagonal,
    );
  }

  @override
  bool shouldRepaint(covariant _PassOrnamentPainter oldDelegate) => false;
}

/// Paints a horizontal dashed rule inside the card.
class _DashedRulePainter extends CustomPainter {
  const _DashedRulePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 5.0;
    const gap = 5.0;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 0.5),
        Offset((x + dash).clamp(0.0, size.width), 0.5),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRulePainter oldDelegate) =>
      oldDelegate.color != color;
}
