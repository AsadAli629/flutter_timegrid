import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:material_ui/material_ui.dart';

/// Design tokens, curated event palette, and Material 3 light/dark themes
/// for the `flutter_timegrid` glassmorphism showcase.
class AppTheme {
  const AppTheme._();

  /// Primary seed color used to generate Material 3 light and dark schemes.
  static const Color seedColor = Color(0xFF4F46E5);

  /// Curated harmonious event palette (7 colors).
  static const List<Color> eventPalette = [
    Color(0xFF6366F1), // Indigo
    Color(0xFF0EA5E9), // Sky
    Color(0xFF14B8A6), // Teal
    Color(0xFF8B5CF6), // Violet
    Color(0xFFF59E0B), // Amber
    Color(0xFFEC4899), // Pink
    Color(0xFF10B981), // Emerald
  ];

  /// Builds the Material 3 [ThemeData] for [brightness].
  static ThemeData materialTheme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    final isLight = brightness == Brightness.light;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      switchTheme: isLight
          ? SwitchThemeData(
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return scheme.primary;
                }
                return const Color(0xFFE2E8F0);
              }),
              trackOutlineColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.transparent;
                }
                return const Color(0xFF94A3B8);
              }),
              thumbColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return scheme.onPrimary;
                }
                return const Color(0xFF475569);
              }),
            )
          : null,
    );
  }

  /// Builds a matching [TimeGridThemeData] for [theme].
  static TimeGridThemeData timeGridTheme(ThemeData theme) {
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return TimeGridThemeData.fromTheme(theme).copyWith(
      primaryColor: scheme.primary,
      backgroundColor: isDark
          ? const Color(0xFF121426).withValues(alpha: 0.92)
          : const Color(0xFFFFFFFF).withValues(alpha: 0.90),
      surfaceColor: isDark
          ? const Color(0xFF1A1D35).withValues(alpha: 0.94)
          : const Color(0xFFF8FAFC).withValues(alpha: 0.94),
      headerBackgroundColor: Colors.transparent,
      gridLineColor: scheme.outlineVariant.withValues(alpha: 0.45),
      halfHourLineColor: scheme.outlineVariant.withValues(alpha: 0.22),
      todayHighlightColor: scheme.primary,
      currentTimeIndicatorColor: const Color(0xFFF43F5E),
      selectionColor: scheme.primary.withValues(alpha: 0.18),
      dragGhostColor: scheme.primary.withValues(alpha: 0.25),
      eventDefaultColor: eventPalette.first,
      eventBorderRadius: const BorderRadius.all(Radius.circular(12)),
      eventSpacing: 2.0,
      timeLabelWidth: 60.0,
    );
  }
}
