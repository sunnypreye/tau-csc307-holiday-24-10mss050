import 'package:app1_student_pass/app.dart';
import 'package:app1_student_pass/design/theme_controller.dart';
import 'package:app1_student_pass/domain/student_profile.dart';
import 'package:app1_student_pass/screens/pass_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps the complete Campus Pass app at a deterministic size and brightness.
Future<void> pumpPass(
  WidgetTester tester, {
  Size size = const Size(430, 932),
  Brightness brightness = Brightness.light,
  StudentProfile profile = StudentProfile.current,
  ThemeController? controller,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

  await tester.pumpWidget(
    StudentPassApp(profile: profile, controller: controller),
  );
  await tester.pumpAndSettle();
}

/// Brightness currently painted by the app.
Brightness screenBrightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(PassScreen))).brightness;

/// Theme mode handed to [MaterialApp].
ThemeMode? appThemeMode(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

/// Colours of the full-page background gradient.
List<Color> backgroundColors(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(find.byKey(PassScreen.backgroundKey));
  final gradient =
      (box.decoration as BoxDecoration).gradient! as LinearGradient;
  return gradient.colors;
}

/// Scrolls [finder] into view and taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pump();
}
