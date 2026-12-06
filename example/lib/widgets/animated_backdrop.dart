import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Subtle shifting gradient background with large blurred color orbs.
class AnimatedBackdrop extends StatefulWidget {
  /// Creates an [AnimatedBackdrop].
  const AnimatedBackdrop({super.key, required this.child});

  /// Foreground UI rendered above the backdrop.
  final Widget child;

  @override
  State<AnimatedBackdrop> createState() => _AnimatedBackdropState();
}

class _AnimatedBackdropState extends State<AnimatedBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark
        ? const [Color(0xFF0A0F24), Color(0xFF141136), Color(0xFF1A0E30)]
        : const [Color(0xFFF3F6FC), Color(0xFFEEF2FB), Color(0xFFEBF4F8)];

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final dx = math.sin(t * math.pi * 2) * 32;
        final dy = math.cos(t * math.pi * 2) * 24;

        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Violet orb behind top-left sidebar & header.
              Positioned(
                top: -90 + dy,
                left: -70 + dx,
                child: _Orb(
                  size: 360,
                  color: isDark
                      ? const Color(0xFF8B5CF6).withValues(alpha: 0.36)
                      : const Color(0xFF8B5CF6).withValues(alpha: 0.34),
                ),
              ),
              // Teal orb behind lower-left sidebar & bottom edge.
              Positioned(
                bottom: -110 - dy,
                left: 80 - dx * 0.6,
                child: _Orb(
                  size: 340,
                  color: isDark
                      ? const Color(0xFF14B8A6).withValues(alpha: 0.30)
                      : const Color(0xFF14B8A6).withValues(alpha: 0.32),
                ),
              ),
              // Pink orb behind top-center header & upper sidebar.
              Positioned(
                top: 40 - dy * 0.5,
                right: 160 + dx * 0.7,
                child: _Orb(
                  size: 300,
                  color: isDark
                      ? const Color(0xFFEC4899).withValues(alpha: 0.30)
                      : const Color(0xFFEC4899).withValues(alpha: 0.30),
                ),
              ),
              // Blue orb behind right header & bottom-right edge.
              Positioned(
                bottom: -80 + dy * 0.5,
                right: -60 - dx,
                child: _Orb(
                  size: 360,
                  color: isDark
                      ? const Color(0xFF3B82F6).withValues(alpha: 0.36)
                      : const Color(0xFF3B82F6).withValues(alpha: 0.34),
                ),
              ),
              child!,
            ],
          ),
        );
      },
      child: widget.child,
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}
