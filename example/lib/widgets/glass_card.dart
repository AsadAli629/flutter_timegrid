import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Reusable glassmorphism surface with `BackdropFilter` blur, 1 px border,
/// rounded corners, soft shadow, and a `RepaintBoundary` for performance.
class GlassCard extends StatelessWidget {
  /// Creates a [GlassCard].
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.borderRadius = 14.0,
    this.blurSigma = 18.0,
    this.tintOpacity,
  });

  /// Content rendered inside the glass panel.
  final Widget child;

  /// Inner padding around [child].
  final EdgeInsetsGeometry padding;

  /// Corner radius in logical pixels.
  final double borderRadius;

  /// Gaussian blur sigma for [BackdropFilter].
  final double blurSigma;

  /// Optional override for surface tint opacity.
  final double? tintOpacity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Balanced translucency + subtle inner gradient while preserving WCAG AA
    // contrast for dark/light foreground text.
    final topAlpha = tintOpacity ?? (isDark ? 0.60 : 0.66);
    final bottomAlpha = (topAlpha - 0.14).clamp(0.35, 0.95);
    final topColor = isDark
        ? const Color(0xFF22274A).withValues(alpha: topAlpha)
        : Colors.white.withValues(alpha: topAlpha);
    final bottomColor = isDark
        ? const Color(0xFF14172E).withValues(alpha: bottomAlpha)
        : Colors.white.withValues(alpha: bottomAlpha);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.18)
        : Colors.white.withValues(alpha: 0.72);
    final shadowColor = isDark
        ? Colors.black.withValues(alpha: 0.32)
        : const Color(0xFF1E293B).withValues(alpha: 0.08);

    final radius = BorderRadius.circular(borderRadius);

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [topColor, bottomColor],
                ),
                borderRadius: radius,
                border: Border.all(color: borderColor, width: 1.0),
              ),
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  Padding(
                    padding: padding,
                    child: Material(
                      type: MaterialType.transparency,
                      child: child,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 1,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.0),
                              Colors.white.withValues(
                                alpha: isDark ? 0.40 : 0.95,
                              ),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive glass icon button with hover elevation and keyboard focus.
class GlassIconButton extends StatefulWidget {
  /// Creates a [GlassIconButton].
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  /// Icon displayed inside the button.
  final IconData icon;

  /// Accessibility tooltip.
  final String tooltip;

  /// Tap callback.
  final VoidCallback onPressed;

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: disableAnim
              ? Duration.zero
              : const Duration(milliseconds: 160),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: _hovered
                ? scheme.primary.withValues(alpha: isDark ? 0.24 : 0.14)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.white.withValues(alpha: 0.72)),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.14)
                  : const Color(0xFFDCE3EF),
            ),
          ),
          child: IconButton(
            onPressed: widget.onPressed,
            icon: Icon(widget.icon, size: 20),
            visualDensity: VisualDensity.compact,
          ),
        ),
      ),
    );
  }
}
