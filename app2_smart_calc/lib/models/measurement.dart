/// The three physical quantities supported by SmartCalc's converter.
enum Dimension {
  temperature(
    label: 'Temperature',
    blurb: 'Heat and cold across Celsius, Fahrenheit and Kelvin.',
  ),
  length(
    label: 'Length',
    blurb: 'Distance from millimetres to kilometres and feet.',
  ),
  weight(label: 'Weight', blurb: 'Mass from milligrams to tonnes and pounds.');

  const Dimension({required this.label, required this.blurb});

  /// Human-readable category name.
  final String label;

  /// One-line description of the category.
  final String blurb;

  /// Unit selected in the "From" picker when the category is chosen.
  ///
  /// These are getters rather than enum constructor arguments because the
  /// unit enum itself refers back to [Dimension], and constant enum values
  /// cannot depend on each other in a cycle.
  MeasurementUnit get defaultFrom => switch (this) {
    Dimension.temperature => MeasurementUnit.celsius,
    Dimension.length => MeasurementUnit.metre,
    Dimension.weight => MeasurementUnit.kilogram,
  };

  /// Unit selected in the "To" picker when the category is chosen.
  MeasurementUnit get defaultTo => switch (this) {
    Dimension.temperature => MeasurementUnit.fahrenheit,
    Dimension.length => MeasurementUnit.foot,
    Dimension.weight => MeasurementUnit.pound,
  };

  /// Every unit that belongs to this dimension, in display order.
  List<MeasurementUnit> get units => MeasurementUnit.values
      .where((unit) => unit.dimension == this)
      .toList(growable: false);
}

/// Units supported by the converter.
///
/// Linear units convert to a dimension base ([toBase]) and back ([fromBase]);
/// the temperature base is kelvin, the length base is metre and the weight
/// base is kilogram. The foot and pound factors preserve the exact constants
/// stated in the TAU-CSC 307 brief:
///
/// * 1 metre = 3.28084 feet and 1 foot = 0.3048 metres
/// * 1 kilogram = 2.20462 pounds and 1 pound = 0.453592 kilograms
/// * 1 kilogram = 1,000 grams = 1,000,000 milligrams = 0.001 tonnes
/// * 1 metre = 100 centimetres = 1,000 millimetres = 0.001 kilometres
enum MeasurementUnit {
  celsius('°C', 'Celsius', Dimension.temperature),
  fahrenheit('°F', 'Fahrenheit', Dimension.temperature),
  kelvin('K', 'Kelvin', Dimension.temperature),

  millimetre('mm', 'Millimetre', Dimension.length),
  centimetre('cm', 'Centimetre', Dimension.length),
  metre('m', 'Metre', Dimension.length),
  kilometre('km', 'Kilometre', Dimension.length),
  foot('ft', 'Foot', Dimension.length),

  milligram('mg', 'Milligram', Dimension.weight),
  gram('g', 'Gram', Dimension.weight),
  kilogram('kg', 'Kilogram', Dimension.weight),
  tonne('t', 'Tonne', Dimension.weight),
  pound('lb', 'Pound', Dimension.weight);

  const MeasurementUnit(this.symbol, this.name, this.dimension);

  /// Short display symbol, e.g. "°C", "kg" or "ft".
  final String symbol;

  /// Full unit name, e.g. "Kilogram".
  final String name;

  /// Quantity this unit measures.
  final Dimension dimension;

  /// Whether this unit measures temperature.
  bool get isTemperature => dimension == Dimension.temperature;

  /// Lowest physically valid value in this unit, or `null` for dimensions
  /// that only forbid negative values.
  ///
  /// * Celsius: -273.15 °C
  /// * Fahrenheit: -459.67 °F
  /// * Kelvin: 0 K
  double? get absoluteZero => switch (this) {
    MeasurementUnit.celsius => -273.15,
    MeasurementUnit.fahrenheit => -459.67,
    MeasurementUnit.kelvin => 0,
    _ => null,
  };

  /// Converts [value] in this unit to the dimension's base unit.
  double toBase(double value) => switch (this) {
    MeasurementUnit.celsius => value + 273.15,
    MeasurementUnit.fahrenheit => (value - 32) * 5 / 9 + 273.15,
    MeasurementUnit.kelvin => value,
    MeasurementUnit.millimetre => value / 1000,
    MeasurementUnit.centimetre => value / 100,
    MeasurementUnit.metre => value,
    MeasurementUnit.kilometre => value * 1000,
    MeasurementUnit.foot => value * 0.3048,
    MeasurementUnit.milligram => value / 1000000,
    MeasurementUnit.gram => value / 1000,
    MeasurementUnit.kilogram => value,
    MeasurementUnit.tonne => value * 1000,
    MeasurementUnit.pound => value * 0.453592,
  };

  /// Converts [value] in the dimension's base unit back to this unit.
  double fromBase(double value) => switch (this) {
    MeasurementUnit.celsius => value - 273.15,
    MeasurementUnit.fahrenheit => (value - 273.15) * 9 / 5 + 32,
    MeasurementUnit.kelvin => value,
    MeasurementUnit.millimetre => value * 1000,
    MeasurementUnit.centimetre => value * 100,
    MeasurementUnit.metre => value,
    MeasurementUnit.kilometre => value / 1000,
    MeasurementUnit.foot => value * 3.28084,
    MeasurementUnit.milligram => value * 1000000,
    MeasurementUnit.gram => value * 1000,
    MeasurementUnit.kilogram => value,
    MeasurementUnit.tonne => value / 1000,
    MeasurementUnit.pound => value * 2.20462,
  };
}
