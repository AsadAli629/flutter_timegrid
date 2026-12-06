import 'package:material_ui/material_ui.dart';

/// Luminance-based foreground contrast helper for custom event colors.
class ColorContrast {
  const ColorContrast._();

  /// Returns a high-contrast text color (white on dark backgrounds, near-black
  /// on light backgrounds) for [background].
  static Color contrastingTextColor(Color background) {
    return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF1C1B1F);
  }
}
