import 'package:material_ui/material_ui.dart';

/// Holds the user's Light/Dark preference for the current app session.
///
/// The controller starts in [ThemeMode.system] so a fresh launch follows the
/// device brightness. The first use of the Day/Night switch pins the choice to
/// [ThemeMode.light] or [ThemeMode.dark] until the app is restarted.
class ThemeController extends ChangeNotifier {
  ThemeController({ThemeMode initialMode = ThemeMode.system})
    : _mode = initialMode;

  ThemeMode _mode;

  /// Current theme mode passed to `MaterialApp.themeMode`.
  ThemeMode get mode => _mode;

  /// Whether Dark Mode has been explicitly selected.
  bool get isDark => _mode == ThemeMode.dark;

  /// Resolves the brightness that [mode] produces for [platformBrightness].
  Brightness brightnessFor(Brightness platformBrightness) {
    return switch (_mode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => platformBrightness,
    };
  }

  /// Applies Light Mode when [enabled] is `false` and Dark Mode when `true`.
  ///
  /// Listeners are notified only when the mode actually changes.
  void setDarkMode(bool enabled) {
    final next = enabled ? ThemeMode.dark : ThemeMode.light;
    if (next == _mode) {
      return;
    }
    _mode = next;
    notifyListeners();
  }

  /// Flips the currently selected mode between Light and Dark.
  void toggle() => setDarkMode(!isDark);
}

/// Makes a [ThemeController] available to the widget tree and rebuilds
/// dependants whenever the controller notifies.
class ThemeScope extends InheritedNotifier<ThemeController> {
  const ThemeScope({
    super.key,
    required ThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static ThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ThemeScope>();
    assert(scope != null, 'No ThemeScope found above this context.');
    return scope!.notifier!;
  }
}
