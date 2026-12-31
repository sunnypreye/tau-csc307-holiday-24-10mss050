import 'package:material_ui/material_ui.dart';

import '../design/calc_colors.dart';

/// Shared rounded paper card used for forms and lists across SmartCalc.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: CalcColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: CalcColors.outline),
        boxShadow: [
          BoxShadow(
            color: CalcColors.emeraldDeep.withValues(alpha: 0.06),
            blurRadius: 26,
            spreadRadius: -10,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}
