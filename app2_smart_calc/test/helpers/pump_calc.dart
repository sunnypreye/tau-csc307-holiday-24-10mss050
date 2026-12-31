import 'package:app2_smart_calc/app.dart';
import 'package:app2_smart_calc/design/smart_theme.dart';
import 'package:app2_smart_calc/features/shell/calculator_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps the full SmartCalc app at a fixed logical [size].
Future<void> pumpCalc(
  WidgetTester tester, {
  Size size = const Size(430, 932),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const SmartCalcApp());
  await tester.pumpAndSettle();
}

/// Pumps an arbitrary [home] widget with the SmartCalc theme, useful for
/// testing one page in isolation.
Future<void> pumpCalcHome(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(430, 932),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(MaterialApp(theme: SmartTheme.light(), home: home));
  await tester.pumpAndSettle();
}

/// Taps the CGPA destination in whichever navigation (bottom bar on phones,
/// side panel on wide screens) is currently on screen.
Future<void> openGpa(WidgetTester tester) async {
  await tester.tap(find.text('CGPA'));
  await tester.pumpAndSettle();
}

/// Taps the Converter destination in the active navigation.
Future<void> openConverter(WidgetTester tester) async {
  await tester.tap(find.text('Converter'));
  await tester.pumpAndSettle();
}

/// Whether the shell is currently showing its wide side navigation.
bool usesSideNav(WidgetTester tester) {
  return find.byKey(CalculatorShell.sideNavKey).evaluate().isNotEmpty;
}
