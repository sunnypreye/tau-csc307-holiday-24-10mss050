import 'package:material_ui/material_ui.dart';

import 'design/pass_theme.dart';
import 'design/theme_controller.dart';
import 'domain/student_profile.dart';
import 'screens/pass_screen.dart';

/// Root widget of the Campus Pass — Student Digital ID & Profile Card app.
class StudentPassApp extends StatefulWidget {
  const StudentPassApp({
    super.key,
    this.profile = StudentProfile.current,
    this.controller,
  });

  /// Profile to render. Defaults to [StudentProfile.current].
  final StudentProfile profile;

  /// Optional externally owned controller, useful for tests or previews.
  ///
  /// When omitted the app creates and disposes its own [ThemeController].
  final ThemeController? controller;

  @override
  State<StudentPassApp> createState() => _StudentPassAppState();
}

class _StudentPassAppState extends State<StudentPassApp> {
  late final ThemeController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ThemeController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _controller,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'Campus Pass — Student Digital ID',
            debugShowCheckedModeBanner: false,
            theme: PassTheme.light(),
            darkTheme: PassTheme.dark(),
            themeMode: _controller.mode,
            home: PassScreen(profile: widget.profile),
          );
        },
      ),
    );
  }
}
