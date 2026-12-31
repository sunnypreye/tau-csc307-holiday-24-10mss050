import 'package:material_ui/material_ui.dart';

import 'design/smart_theme.dart';
import 'features/shell/calculator_shell.dart';

/// Root widget for SmartCalc — Smart Unit & CGPA Calculator.
///
/// The app deliberately ships one warm, light identity (ivory paper, deep
/// emerald and gold) rather than a system dark mode, matching its editorial
/// "study desk" look.
class SmartCalcApp extends StatelessWidget {
  const SmartCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartCalc',
      debugShowCheckedModeBanner: false,
      theme: SmartTheme.light(),
      home: const CalculatorShell(),
    );
  }
}
