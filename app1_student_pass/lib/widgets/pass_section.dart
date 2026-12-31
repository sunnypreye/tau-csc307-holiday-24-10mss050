import 'package:material_ui/material_ui.dart';

import '../design/palette.dart';
import '../design/pass_theme.dart';

/// A rounded surface card with an icon chip, a serif heading and body content.
///
/// All secondary panels on the pass (About, Academic record and Contact) are
/// built from this one shell so spacing, corners and theming stay consistent.
class PassSection extends StatelessWidget {
  const PassSection({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.caption,
  });

  final IconData icon;
  final String title;
  final String? caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = PassPalette.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.outline),
        boxShadow: [
          BoxShadow(
            color: palette.shadow.withValues(alpha: 0.45),
            blurRadius: 26,
            spreadRadius: -10,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: palette.emeraldTint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, size: 20, color: palette.emerald),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: PassFonts.serif,
                        fontSize: 22,
                        height: 1.15,
                        color: palette.ink,
                      ),
                    ),
                    if (caption != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        caption!,
                        style: TextStyle(
                          fontFamily: PassFonts.sans,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
