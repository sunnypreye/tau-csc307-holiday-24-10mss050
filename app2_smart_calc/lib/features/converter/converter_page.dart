import 'package:material_ui/material_ui.dart';

import '../../logic/unit_converter.dart';
import '../../models/conversion_result.dart';
import '../../models/measurement.dart';
import '../../widgets/page_heading.dart';
import 'widgets/conversion_result_panel.dart';
import 'widgets/converter_input_card.dart';
import 'widgets/unit_picker.dart';

/// Unit Converter tool: temperature, length and weight conversion with live,
/// validated results.
class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  /// Below this content width the input card and result panel stack.
  static const double wideBreakpoint = 820;

  static const Key wideLayoutKey = Key('converterWideLayout');
  static const Key stackedLayoutKey = Key('converterStackedLayout');

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController _valueController = TextEditingController();

  Dimension _dimension = Dimension.temperature;
  MeasurementUnit _from = Dimension.temperature.defaultFrom;
  MeasurementUnit _to = Dimension.temperature.defaultTo;

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  void _selectDimension(Dimension dimension) {
    if (dimension == _dimension) {
      return;
    }
    setState(() {
      _dimension = dimension;
      _from = dimension.defaultFrom;
      _to = dimension.defaultTo;
      _valueController.clear();
    });
  }

  void _swapUnits() {
    setState(() {
      final previousFrom = _from;
      _from = _to;
      _to = previousFrom;
    });
  }

  void _clearValue() {
    _valueController.clear();
    setState(() {});
  }

  Future<void> _pickUnit({required bool isFrom}) async {
    final picked = await showUnitPickerSheet(
      context,
      units: _dimension.units,
      selected: isFrom ? _from : _to,
      title: isFrom ? 'Convert from' : 'Convert to',
      subtitle: 'Choose a ${_dimension.label.toLowerCase()} unit',
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (isFrom) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  /// Derives the current input error (if any) and conversion result from the
  /// text field, selected units and category. Invalid input never produces a
  /// result.
  ({String? error, ConversionResult? result}) _deriveOutcome() {
    final raw = _valueController.text;
    if (raw.trim().isEmpty) {
      return (error: null, result: null);
    }

    final validationError = UnitConverter.validateInput(raw, _from);
    if (validationError != null) {
      return (error: validationError, result: null);
    }

    try {
      final input = UnitConverter.parseValue(raw);
      final output = UnitConverter.convert(value: input, from: _from, to: _to);
      return (
        error: null,
        result: ConversionResult(
          inputValue: input,
          outputValue: output,
          from: _from,
          to: _to,
        ),
      );
    } on ConversionException catch (exception) {
      return (error: exception.message, result: null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final outcome = _deriveOutcome();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontal = width < 380
            ? 14.0
            : width < 700
            ? 20.0
            : width < 1100
            ? 32.0
            : 40.0;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 44),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const PageHeading(
                    eyebrow: 'UNIT CONVERTER',
                    title: 'Convert without the guesswork',
                    subtitle:
                        'Pick a category, choose two units and type a value — '
                        'SmartCalc converts it instantly.',
                  ),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, inner) {
                      final inputCard = ConverterInputCard(
                        dimension: _dimension,
                        from: _from,
                        to: _to,
                        controller: _valueController,
                        errorText: outcome.error,
                        onChanged: (_) => setState(() {}),
                        onDimensionSelected: _selectDimension,
                        onFromTap: () => _pickUnit(isFrom: true),
                        onToTap: () => _pickUnit(isFrom: false),
                        onSwap: _swapUnits,
                        onClear: _clearValue,
                      );
                      final resultPanel = ConversionResultPanel(
                        result: outcome.result,
                        errorMessage: outcome.error,
                      );

                      if (inner.maxWidth >= ConverterPage.wideBreakpoint) {
                        return Row(
                          key: ConverterPage.wideLayoutKey,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: inputCard),
                            const SizedBox(width: 26),
                            Expanded(flex: 5, child: resultPanel),
                          ],
                        );
                      }
                      return Column(
                        key: ConverterPage.stackedLayoutKey,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          inputCard,
                          const SizedBox(height: 16),
                          resultPanel,
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
