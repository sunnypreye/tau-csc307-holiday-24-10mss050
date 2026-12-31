import 'package:material_ui/material_ui.dart';

import '../../../design/calc_colors.dart';
import '../../../design/smart_theme.dart';
import '../../../models/measurement.dart';
import '../../../widgets/surface_card.dart';
import 'dimension_tabs.dart';
import 'unit_picker.dart';

/// Paper card that holds the converter's category tabs, value field, unit
/// pickers and swap/clear actions.
class ConverterInputCard extends StatelessWidget {
  const ConverterInputCard({
    super.key,
    required this.dimension,
    required this.from,
    required this.to,
    required this.controller,
    required this.errorText,
    required this.onChanged,
    required this.onDimensionSelected,
    required this.onFromTap,
    required this.onToTap,
    required this.onSwap,
    required this.onClear,
  });

  static const Key cardKey = Key('converterInputCard');
  static const Key valueFieldKey = Key('converterValueField');
  static const Key clearButtonKey = Key('clearValueButton');
  static const Key swapButtonKey = Key('swapUnitsButton');
  static const Key fromButtonKey = Key('fromUnitButton');
  static const Key toButtonKey = Key('toUnitButton');

  final Dimension dimension;
  final MeasurementUnit from;
  final MeasurementUnit to;
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final ValueChanged<Dimension> onDimensionSelected;
  final VoidCallback onFromTap;
  final VoidCallback onToTap;
  final VoidCallback onSwap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.isNotEmpty;
    final clearColor = hasText
        ? CalcColors.emerald
        : CalcColors.inkMuted.withValues(alpha: 0.45);
    final hint = dimension == Dimension.temperature
        ? 'Temperature accepts negative values down to absolute zero (0 K).'
        : '${dimension.label} values cannot be negative.';

    return SurfaceCard(
      key: cardKey,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DimensionTabs(selected: dimension, onSelected: onDimensionSelected),
          const SizedBox(height: 18),
          Row(
            children: [
              const Text(
                'VALUE',
                style: TextStyle(
                  fontFamily: CalcFonts.sans,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                  color: CalcColors.inkSoft,
                ),
              ),
              const Spacer(),
              TextButton(
                key: clearButtonKey,
                onPressed: hasText ? onClear : null,
                style: TextButton.styleFrom(
                  disabledForegroundColor: CalcColors.inkMuted.withValues(
                    alpha: 0.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.close_rounded, size: 15, color: clearColor),
                    const SizedBox(width: 4),
                    const Text('Clear'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          TextField(
            key: valueFieldKey,
            controller: controller,
            onChanged: onChanged,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            textInputAction: TextInputAction.done,
            cursorColor: CalcColors.emerald,
            style: const TextStyle(
              fontFamily: CalcFonts.sans,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
              color: CalcColors.ink,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. 25',
              errorText: errorText,
              errorMaxLines: 3,
              suffixIconConstraints: const BoxConstraints(
                minWidth: 52,
                minHeight: 40,
              ),
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 12, left: 8),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: CalcColors.emeraldTint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      from.symbol,
                      style: const TextStyle(
                        fontFamily: CalcFonts.sans,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: CalcColors.emerald,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: UnitPickerButton(
                  key: fromButtonKey,
                  role: 'FROM',
                  unit: from,
                  onTap: onFromTap,
                ),
              ),
              const SizedBox(width: 6),
              _SwapButton(onTap: onSwap),
              const SizedBox(width: 6),
              Expanded(
                child: UnitPickerButton(
                  key: toButtonKey,
                  role: 'TO',
                  unit: to,
                  onTap: onToTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 14,
                  color: CalcColors.inkMuted,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  hint,
                  style: const TextStyle(
                    fontFamily: CalcFonts.sans,
                    fontSize: 11.5,
                    height: 1.45,
                    color: CalcColors.inkMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SwapButton extends StatelessWidget {
  const _SwapButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Swap units',
      child: Semantics(
        button: true,
        label: 'Swap units',
        onTap: onTap,
        child: ExcludeSemantics(
          child: Material(
            color: CalcColors.emerald,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ConverterInputCard.swapButtonKey,
              onTap: onTap,
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  Icons.swap_vert_rounded,
                  size: 20,
                  color: CalcColors.onDark,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
