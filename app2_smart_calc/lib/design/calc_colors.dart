import 'package:material_ui/material_ui.dart';

/// Colour tokens for the SmartCalc identity: ivory paper, deep emerald, warm
/// gold and a coral accent. SmartCalc ships in this single light theme.
abstract final class CalcColors {
  static const Color background = Color(0xFFF5F0E5);
  static const Color backgroundAlt = Color(0xFFEFE8D9);
  static const Color surface = Color(0xFFFFFDF8);
  static const Color surfaceTint = Color(0xFFF2ECDF);
  static const Color outline = Color(0xFFE2D9C6);

  static const Color ink = Color(0xFF17231F);
  static const Color inkSoft = Color(0xFF4C5C56);
  static const Color inkMuted = Color(0xFF6B7872);

  static const Color emerald = Color(0xFF0F5B48);
  static const Color emeraldDeep = Color(0xFF07382C);
  static const Color emeraldTint = Color(0xFFDDEFE7);
  static const Color gold = Color(0xFFC9922E);
  static const Color goldSoft = Color(0xFFF5E4C3);
  static const Color coral = Color(0xFFC8553D);

  static const Color onDark = Color(0xFFFFFBF2);
  static const Color onDarkMuted = Color(0xFFB9D2C7);
  static const Color error = Color(0xFFB3261E);

  /// Gradient used on dark emerald panels (result card, GPA summary, side nav
  /// selection).
  static const LinearGradient emeraldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF11614D), Color(0xFF0A4033), Color(0xFF052A21)],
    stops: [0.0, 0.55, 1.0],
  );

  /// Gold gradient used for small highlights and avatar rings.
  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF5D79E), Color(0xFFC9922E)],
  );

  /// Page background gradient shared by both tools.
  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [background, backgroundAlt],
  );
}
