import 'package:material_ui/material_ui.dart';

/// Colour tokens for the Campus Pass visual identity: deep emerald, warm gold
/// and ivory paper. Two complete palettes are provided, one per brightness.
@immutable
class PassPalette {
  const PassPalette({
    required this.brightness,
    required this.background,
    required this.backgroundAlt,
    required this.surface,
    required this.surfaceTint,
    required this.outline,
    required this.ink,
    required this.inkSoft,
    required this.inkMuted,
    required this.emerald,
    required this.emeraldDeep,
    required this.emeraldTint,
    required this.gold,
    required this.goldSoft,
    required this.onCard,
    required this.onCardMuted,
    required this.cardBorder,
    required this.error,
    required this.shadow,
  });

  final Brightness brightness;

  /// Page gradient start and end colours.
  final Color background;
  final Color backgroundAlt;

  /// Card surface and a slightly warmer tint for inner wells.
  final Color surface;
  final Color surfaceTint;
  final Color outline;

  /// Text colours on page surfaces.
  final Color ink;
  final Color inkSoft;
  final Color inkMuted;

  /// Brand colours.
  final Color emerald;
  final Color emeraldDeep;
  final Color emeraldTint;
  final Color gold;
  final Color goldSoft;

  /// Text and detail colours used on top of the dark ID card.
  final Color onCard;
  final Color onCardMuted;
  final Color cardBorder;

  final Color error;
  final Color shadow;

  static const PassPalette light = PassPalette(
    brightness: Brightness.light,
    background: Color(0xFFF7F2E7),
    backgroundAlt: Color(0xFFEFE7D6),
    surface: Color(0xFFFFFDF8),
    surfaceTint: Color(0xFFF4EEE0),
    outline: Color(0xFFE5DCC8),
    ink: Color(0xFF14231E),
    inkSoft: Color(0xFF4E5F58),
    inkMuted: Color(0xFF6C7973),
    emerald: Color(0xFF0F5B48),
    emeraldDeep: Color(0xFF07382C),
    emeraldTint: Color(0xFFDDEFE7),
    gold: Color(0xFFC9922E),
    goldSoft: Color(0xFFF5E4C3),
    onCard: Color(0xFFFFFBF2),
    onCardMuted: Color(0xFFB9D2C7),
    cardBorder: Color(0xFF2E6E5C),
    error: Color(0xFFB3261E),
    shadow: Color(0x1F0A2A21),
  );

  static const PassPalette dark = PassPalette(
    brightness: Brightness.dark,
    background: Color(0xFF071411),
    backgroundAlt: Color(0xFF0D211B),
    surface: Color(0xFF10261F),
    surfaceTint: Color(0xFF17332A),
    outline: Color(0xFF25463B),
    ink: Color(0xFFF5F1E6),
    inkSoft: Color(0xFFBDD0C8),
    inkMuted: Color(0xFF8AA198),
    emerald: Color(0xFF3FA588),
    emeraldDeep: Color(0xFF062E24),
    emeraldTint: Color(0xFF163A30),
    gold: Color(0xFFE5B25D),
    goldSoft: Color(0xFF3B3120),
    onCard: Color(0xFFFFFBF2),
    onCardMuted: Color(0xFFB9D2C7),
    cardBorder: Color(0xFF3B7563),
    error: Color(0xFFF2B8B5),
    shadow: Color(0x66000000),
  );

  /// Palette matching the active theme brightness.
  static PassPalette of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? dark : light;
  }
}
