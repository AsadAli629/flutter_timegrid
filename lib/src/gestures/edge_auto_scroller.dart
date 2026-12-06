import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Drives smooth edge auto-scrolling when a pointer drags near a viewport edge.
class EdgeAutoScroller {
  /// Creates an [EdgeAutoScroller].
  EdgeAutoScroller({this.edgeThreshold = 40.0, this.scrollStep = 8.0});

  /// Distance in logical pixels from any viewport edge that triggers scrolling.
  final double edgeThreshold;

  /// Pixels scrolled per tick.
  final double scrollStep;

  Timer? _timer;

  /// Updates auto-scroll direction based on [globalPosition] inside [viewport].
  void update({
    required Offset globalPosition,
    required Rect viewport,
    ScrollController? verticalController,
    ScrollController? horizontalController,
    VoidCallback? onScrolled,
  }) {
    var dy = 0.0;
    var dx = 0.0;

    if (globalPosition.dy < viewport.top + edgeThreshold) {
      dy = -scrollStep;
    } else if (globalPosition.dy > viewport.bottom - edgeThreshold) {
      dy = scrollStep;
    }

    if (globalPosition.dx < viewport.left + edgeThreshold) {
      dx = -scrollStep;
    } else if (globalPosition.dx > viewport.right - edgeThreshold) {
      dx = scrollStep;
    }

    if (dx == 0.0 && dy == 0.0) {
      stop();
      return;
    }

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 32), (_) {
      var didScroll = false;
      if (dy != 0.0 &&
          verticalController != null &&
          verticalController.hasClients) {
        final pos = verticalController.position;
        final target = (pos.pixels + dy).clamp(
          pos.minScrollExtent,
          pos.maxScrollExtent,
        );
        if (target != pos.pixels) {
          verticalController.jumpTo(target);
          didScroll = true;
        }
      }
      if (dx != 0.0 &&
          horizontalController != null &&
          horizontalController.hasClients) {
        final pos = horizontalController.position;
        final target = (pos.pixels + dx).clamp(
          pos.minScrollExtent,
          pos.maxScrollExtent,
        );
        if (target != pos.pixels) {
          horizontalController.jumpTo(target);
          didScroll = true;
        }
      }
      if (didScroll) {
        onScrolled?.call();
      }
    });
  }

  /// Stops any active auto-scroll timer.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Releases resources held by this scroller.
  void dispose() {
    stop();
  }
}
