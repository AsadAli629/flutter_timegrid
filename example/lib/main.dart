import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'example_home_page.dart';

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

/// Root widget for the `flutter_timegrid` example application.
class TimeGridExampleApp extends StatefulWidget {
  /// Creates a [TimeGridExampleApp].
  const TimeGridExampleApp({super.key});

  @override
  State<TimeGridExampleApp> createState() => _TimeGridExampleAppState();
}

class _TimeGridExampleAppState extends State<TimeGridExampleApp> {
  bool _isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_timegrid Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: ExampleHomePage(
        isDark: _isDark,
        onToggleDark: (dark) => setState(() => _isDark = dark),
      ),
    );
  }
}
