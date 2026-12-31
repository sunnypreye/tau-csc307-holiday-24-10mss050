import 'package:material_ui/material_ui.dart';

import '../design/palette.dart';
import '../design/theme_controller.dart';

/// Day/Night pill that switches the whole app between Light and Dark Mode.
///
/// The switch always reflects the brightness currently painted on screen,
/// including the initial system-driven brightness.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  /// Key of the underlying Material [Switch], exposed for tests and tooling.
  static const Key switchKey = Key('themeSwitch');

  /// Key of the accessible semantics node wrapping the switch.
  static const Key semanticsKey = Key('darkModeSemantics');

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);
    final palette = PassPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: palette.outline),
        boxShadow: [
          BoxShadow(
            color: palette.shadow.withValues(alpha: 0.55),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDark ? Icons.light_mode_outlined : Icons.light_mode_rounded,
            size: 17,
            color: isDark ? palette.inkMuted : palette.gold,
          ),
          Semantics(
            key: semanticsKey,
            label: 'Dark mode',
            toggled: isDark,
            enabled: true,
            onTap: () => controller.setDarkMode(!isDark),
            child: ExcludeSemantics(
              child: Switch(
                key: switchKey,
                value: isDark,
                onChanged: controller.setDarkMode,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
          Icon(
            isDark ? Icons.dark_mode_rounded : Icons.dark_mode_outlined,
            size: 17,
            color: isDark ? palette.gold : palette.inkMuted,
          ),
        ],
      ),
    );
  }
}
