import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'example_home_page.dart';
import 'state/example_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    initializeDateFormatting('en'),
    initializeDateFormatting('de'),
    initializeDateFormatting('ar'),
    initializeDateFormatting('ur'),
  ]);
  runApp(const TimeGridExampleApp());
}

/// Root widget for the `flutter_timegrid` glassmorphism showcase app.
class TimeGridExampleApp extends StatefulWidget {
  /// Creates a [TimeGridExampleApp].
  const TimeGridExampleApp({super.key, this.initialDate});

  /// Optional fixed date for deterministic testing.
  final DateTime? initialDate;

  @override
  State<TimeGridExampleApp> createState() => _TimeGridExampleAppState();
}

class _TimeGridExampleAppState extends State<TimeGridExampleApp> {
  late final ExampleState _state;

  @override
  void initState() {
    super.initState();
    _state = ExampleState(initialDate: widget.initialDate);
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        return MaterialApp(
          title: 'flutter_timegrid Showcase',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.materialTheme(Brightness.light),
          darkTheme: AppTheme.materialTheme(Brightness.dark),
          themeMode: _state.isDark ? ThemeMode.dark : ThemeMode.light,
          themeAnimationDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          home: ExampleHomePage(state: _state),
        );
      },
    );
  }
}
