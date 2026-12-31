import 'package:material_ui/material_ui.dart';

import '../../../design/calc_colors.dart';
import '../../../design/smart_theme.dart';
import '../../../models/measurement.dart';

/// Custom three-way category selector for Temperature, Length and Weight.
///
/// On narrower widths the icon stacks above the label so all three options
/// stay on one row and the longest label ("Temperature") never truncates.
/// At wider widths the icon sits beside the label in a compact row.
class DimensionTabs extends StatelessWidget {
  const DimensionTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Dimension selected;
  final ValueChanged<Dimension> onSelected;

  static Key tabKey(Dimension dimension) => Key('dimension-${dimension.name}');

  static IconData iconFor(Dimension dimension) => switch (dimension) {
    Dimension.temperature => Icons.thermostat_rounded,
    Dimension.length => Icons.straighten_rounded,
    Dimension.weight => Icons.monitor_weight_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: CalcColors.surfaceTint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CalcColors.outline),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Below this width a horizontal icon + label row would force
          // "Temperature" to ellipsize on real Poppins metrics (e.g. on a
          // 412 px phone), so those widths use the stacked icon layout.
          final compact = constraints.maxWidth < 365;
          return Row(
            children: [
              for (final dimension in Dimension.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _DimensionTab(
                      dimension: dimension,
                      selected: dimension == selected,
                      compact: compact,
                      onTap: () => onSelected(dimension),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DimensionTab extends StatelessWidget {
  const _DimensionTab({
    required this.dimension,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final Dimension dimension;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      DimensionTabs.iconFor(dimension),
      size: compact ? 18 : 16,
      color: selected ? CalcColors.onDark : CalcColors.inkSoft,
    );
    final label = Flexible(
      child: Text(
        dimension.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: CalcFonts.sans,
          fontSize: compact ? 11 : 12.5,
          fontWeight: FontWeight.w600,
          color: selected ? CalcColors.onDark : CalcColors.inkSoft,
        ),
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: dimension.label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            key: DimensionTabs.tabKey(dimension),
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: compact
                  ? const EdgeInsets.symmetric(horizontal: 4, vertical: 8)
                  : const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
              decoration: BoxDecoration(
                color: selected ? CalcColors.emerald : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: CalcColors.emeraldDeep.withValues(alpha: 0.22),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: compact
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [icon, const SizedBox(height: 3), label],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [icon, const SizedBox(width: 4), label],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
