import 'package:material_ui/material_ui.dart';

import '../../../design/calc_colors.dart';
import '../../../design/smart_theme.dart';
import '../../../models/measurement.dart';

/// Tappable "From"/"To" unit tile. Tapping opens [UnitPickerSheet].
class UnitPickerButton extends StatelessWidget {
  const UnitPickerButton({
    super.key,
    required this.role,
    required this.unit,
    required this.onTap,
  });

  /// Short uppercase role label, either "FROM" or "TO".
  final String role;

  final MeasurementUnit unit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$role unit: ${unit.name}',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: CalcColors.surfaceTint,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 11),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: CalcColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          role,
                          style: const TextStyle(
                            fontFamily: CalcFonts.sans,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.35,
                            color: CalcColors.inkMuted,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.expand_more_rounded,
                        size: 16,
                        color: CalcColors.inkMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    unit.symbol,
                    style: const TextStyle(
                      fontFamily: CalcFonts.sans,
                      fontSize: 19,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      color: CalcColors.emerald,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    unit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: CalcFonts.sans,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: CalcColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the unit chooser as a rounded bottom sheet and resolves to the chosen
/// unit, or `null` when dismissed.
Future<MeasurementUnit?> showUnitPickerSheet(
  BuildContext context, {
  required List<MeasurementUnit> units,
  required MeasurementUnit selected,
  required String title,
  required String subtitle,
}) {
  return showModalBottomSheet<MeasurementUnit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: CalcColors.emeraldDeep.withValues(alpha: 0.45),
    builder: (context) => UnitPickerSheet(
      units: units,
      selected: selected,
      title: title,
      subtitle: subtitle,
    ),
  );
}

/// Bottom-sheet list of the units available for the active category.
class UnitPickerSheet extends StatelessWidget {
  const UnitPickerSheet({
    super.key,
    required this.units,
    required this.selected,
    required this.title,
    required this.subtitle,
  });

  final List<MeasurementUnit> units;
  final MeasurementUnit selected;
  final String title;
  final String subtitle;

  static Key optionKey(MeasurementUnit unit) => Key('unitOption-${unit.name}');

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: maxHeight),
        child: Container(
          decoration: const BoxDecoration(
            color: CalcColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: CalcColors.inkMuted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontFamily: CalcFonts.sans,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: CalcColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontFamily: CalcFonts.sans,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: CalcColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close unit picker',
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final unit in units)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _UnitOption(
                            unit: unit,
                            selected: unit == selected,
                            onTap: () => Navigator.of(context).pop(unit),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitOption extends StatelessWidget {
  const _UnitOption({
    required this.unit,
    required this.selected,
    required this.onTap,
  });

  final MeasurementUnit unit;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: unit.name,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: selected ? CalcColors.emeraldTint : CalcColors.surfaceTint,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            key: UnitPickerSheet.optionKey(unit),
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? CalcColors.emerald : CalcColors.outline,
                  width: selected ? 1.3 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? CalcColors.emerald : CalcColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: selected
                          ? null
                          : Border.all(color: CalcColors.outline),
                    ),
                    child: Text(
                      unit.symbol,
                      style: TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? CalcColors.onDark
                            : CalcColors.emerald,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      unit.name,
                      style: const TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: CalcColors.ink,
                      ),
                    ),
                  ),
                  if (selected)
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: CalcColors.emerald,
                    )
                  else
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: CalcColors.inkMuted,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
