import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/time_grid_builders.dart';
import '../models/time_grid_event.dart';
import '../theme/time_grid_theme_data.dart';
import '../utils/color_contrast.dart';

/// Interactive event card supporting tap, touch long-press drag, mouse
/// body-drag / edge-resize with hover cursors, and desktop keyboard controls.
class TimelineEventCard extends StatefulWidget {
  /// Creates a [TimelineEventCard].
  const TimelineEventCard({
    super.key,
    required this.event,
    required this.size,
    required this.theme,
    required this.use24HourFormat,
    required this.isSelected,
    required this.isDragging,
    required this.canDrag,
    required this.canResize,
    this.localeName,
    this.eventBuilder,
    this.onTap,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
    this.onDragCancel,
    this.onResizeStart,
    this.onResizeUpdate,
    this.onResizeEnd,
    this.onResizeCancel,
    this.onKeyboardMove,
    this.onKeyboardResize,
    this.onKeyboardCancel,
  });

  /// Event represented by this card.
  final TimeGridEvent event;

  /// Rendered dimensions of the card.
  final Size size;

  /// Resolved calendar theme.
  final TimeGridThemeData theme;

  /// Whether to format times in 24-hour format.
  final bool use24HourFormat;

  /// Whether this event is currently selected.
  final bool isSelected;

  /// Whether this event is currently being dragged or resized.
  final bool isDragging;

  /// Whether drag-to-move is enabled for this event.
  final bool canDrag;

  /// Whether edge-resize is enabled for this event.
  final bool canResize;

  /// Optional locale tag for time formatting.
  final String? localeName;

  /// Optional custom event builder.
  final TimeGridEventBuilder? eventBuilder;

  /// Called when the event is tapped or activated with Enter.
  final VoidCallback? onTap;

  /// Called when a drag gesture starts.
  final VoidCallback? onDragStart;

  /// Called when a drag gesture updates with pointer delta and global position.
  final void Function(Offset delta, Offset globalPosition)? onDragUpdate;

  /// Called when a drag gesture completes.
  final VoidCallback? onDragEnd;

  /// Called when a drag gesture is cancelled.
  final VoidCallback? onDragCancel;

  /// Called when a mouse edge-resize gesture starts (`isTopEdge`).
  final void Function(bool isTopEdge)? onResizeStart;

  /// Called when an edge-resize gesture updates with vertical delta and global
  /// position.
  final void Function(double dy, Offset globalPosition)? onResizeUpdate;

  /// Called when an edge-resize gesture completes.
  final VoidCallback? onResizeEnd;

  /// Called when an edge-resize gesture is cancelled.
  final VoidCallback? onResizeCancel;

  /// Called on keyboard arrow move (`dayDelta`, `snapSteps`).
  final void Function(int dayDelta, int snapSteps)? onKeyboardMove;

  /// Called on keyboard Shift+arrow resize (`snapSteps`).
  final void Function(int snapSteps)? onKeyboardResize;

  /// Called on Escape key press.
  final VoidCallback? onKeyboardCancel;

  @override
  State<TimelineEventCard> createState() => _TimelineEventCardState();
}

class _TimelineEventCardState extends State<TimelineEventCard> {
  static const double _edgeHitZone = 8.0;

  bool _isFocused = false;
  bool _hoveringEdge = false;
  bool _mouseResizing = false;
  Offset? _lastLongPressGlobal;

  MouseCursor get _cursor {
    if (_hoveringEdge && widget.canResize) {
      return SystemMouseCursors.resizeUpDown;
    }
    if (widget.canDrag) {
      return widget.isDragging
          ? SystemMouseCursors.grabbing
          : SystemMouseCursors.grab;
    }
    if (widget.onTap != null) {
      return SystemMouseCursors.click;
    }
    return MouseCursor.defer;
  }

  bool _isNearEdge(double localY) {
    if (!widget.canResize) return false;
    return localY <= _edgeHitZone ||
        localY >= widget.size.height - _edgeHitZone;
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final scheme = Theme.of(context).colorScheme;
    final focusColor =
        widget.theme.todayHighlightColor ??
        widget.theme.primaryColor ??
        scheme.primary;
    final defaultBorderColor = widget.theme.backgroundColor ?? scheme.surface;
    final animDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 120);
    final timeRange = _formatTimeRange(event);
    final semanticLabel = _buildSemanticLabel(event, timeRange);
    final customFg = event.color != null
        ? ColorContrast.contrastingTextColor(event.color!)
        : null;
    final titleStyle = customFg != null
        ? (widget.theme.eventTitleTextStyle?.copyWith(color: customFg) ??
              TextStyle(color: customFg, fontWeight: FontWeight.w600))
        : widget.theme.eventTitleTextStyle;
    final subtitleStyle = customFg != null
        ? (widget.theme.eventSubtitleTextStyle?.copyWith(
                color: customFg.withValues(alpha: 0.85),
              ) ??
              TextStyle(color: customFg.withValues(alpha: 0.85)))
        : widget.theme.eventSubtitleTextStyle;

    final cardContent = widget.eventBuilder != null
        ? widget.eventBuilder!(
            context,
            event,
            widget.size,
            widget.isSelected,
            widget.isDragging,
          )
        : Container(
            margin: EdgeInsets.all(widget.theme.eventSpacing),
            decoration: BoxDecoration(
              color: event.color ?? widget.theme.eventDefaultColor,
              borderRadius: widget.theme.eventBorderRadius,
              border: Border.all(
                color: (widget.isSelected || _isFocused)
                    ? focusColor
                    : defaultBorderColor,
                width: (widget.isSelected || _isFocused) ? 2.0 : 0.5,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: titleStyle,
                  ),
                  if (widget.size.height >= 36)
                    Text(
                      timeRange,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: subtitleStyle,
                    ),
                ],
              ),
            ),
          );

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: semanticLabel,
      child: Focus(
        key: ValueKey<String>('event_focus_${event.id}'),
        onFocusChange: (focused) => setState(() => _isFocused = focused),
        onKeyEvent: _handleKeyEvent,
        child: MouseRegion(
          cursor: _cursor,
          onHover: (e) {
            final near = _isNearEdge(e.localPosition.dy);
            if (near != _hoveringEdge) {
              setState(() => _hoveringEdge = near);
            }
          },
          onExit: (_) {
            if (_hoveringEdge) {
              setState(() => _hoveringEdge = false);
            }
          },
          child: RawGestureDetector(
            gestures: <Type, GestureRecognizerFactory>{
              TapGestureRecognizer:
                  GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                    () => TapGestureRecognizer(),
                    (instance) {
                      instance.onTap = widget.onTap;
                    },
                  ),
              if (widget.canDrag)
                LongPressGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      LongPressGestureRecognizer
                    >(
                      () => LongPressGestureRecognizer(
                        supportedDevices: const <PointerDeviceKind>{
                          PointerDeviceKind.touch,
                          PointerDeviceKind.stylus,
                        },
                      ),
                      (instance) {
                        instance.onLongPressStart = (details) {
                          _lastLongPressGlobal = details.globalPosition;
                          widget.onDragStart?.call();
                        };
                        instance.onLongPressMoveUpdate = (details) {
                          final prev =
                              _lastLongPressGlobal ?? details.globalPosition;
                          final delta = details.globalPosition - prev;
                          _lastLongPressGlobal = details.globalPosition;
                          widget.onDragUpdate?.call(
                            delta,
                            details.globalPosition,
                          );
                        };
                        instance.onLongPressEnd = (_) {
                          _lastLongPressGlobal = null;
                          widget.onDragEnd?.call();
                        };
                        instance.onLongPressCancel = () {
                          _lastLongPressGlobal = null;
                          widget.onDragCancel?.call();
                        };
                      },
                    ),
              if (widget.canDrag || widget.canResize)
                PanGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                      () => PanGestureRecognizer(
                        supportedDevices: const <PointerDeviceKind>{
                          PointerDeviceKind.mouse,
                          PointerDeviceKind.trackpad,
                        },
                      )..dragStartBehavior = DragStartBehavior.down,
                      (instance) {
                        instance.onStart = (details) {
                          if (widget.canResize &&
                              _isNearEdge(details.localPosition.dy)) {
                            _mouseResizing = true;
                            final isTop =
                                details.localPosition.dy <= _edgeHitZone;
                            widget.onResizeStart?.call(isTop);
                          } else if (widget.canDrag) {
                            _mouseResizing = false;
                            widget.onDragStart?.call();
                          }
                        };
                        instance.onUpdate = (details) {
                          if (_mouseResizing) {
                            widget.onResizeUpdate?.call(
                              details.delta.dy,
                              details.globalPosition,
                            );
                          } else if (widget.canDrag) {
                            widget.onDragUpdate?.call(
                              details.delta,
                              details.globalPosition,
                            );
                          }
                        };
                        instance.onEnd = (_) {
                          if (_mouseResizing) {
                            _mouseResizing = false;
                            widget.onResizeEnd?.call();
                          } else if (widget.canDrag) {
                            widget.onDragEnd?.call();
                          }
                        };
                        instance.onCancel = () {
                          if (_mouseResizing) {
                            _mouseResizing = false;
                            widget.onResizeCancel?.call();
                          } else if (widget.canDrag) {
                            widget.onDragCancel?.call();
                          }
                        };
                      },
                    ),
            },
            child: AnimatedOpacity(
              duration: animDuration,
              opacity: widget.isDragging ? 0.45 : 1.0,
              child: cardContent,
            ),
          ),
        ),
      ),
    );
  }

  String _buildSemanticLabel(TimeGridEvent event, String timeRange) {
    final location = event.location;
    if (location != null && location.isNotEmpty) {
      return '${event.title}, $timeRange, $location';
    }
    return '${event.title}, $timeRange';
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent keyEvent) {
    if (keyEvent is! KeyDownEvent && keyEvent is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = keyEvent.logicalKey;

    if (key == LogicalKeyboardKey.escape) {
      widget.onKeyboardCancel?.call();
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      widget.onTap?.call();
      return KeyEventResult.handled;
    }

    final isShift = HardwareKeyboard.instance.isShiftPressed;
    if (isShift && widget.canResize) {
      if (key == LogicalKeyboardKey.arrowUp) {
        widget.onKeyboardResize?.call(-1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowDown) {
        widget.onKeyboardResize?.call(1);
        return KeyEventResult.handled;
      }
    }

    if (widget.canDrag) {
      if (key == LogicalKeyboardKey.arrowUp) {
        widget.onKeyboardMove?.call(0, -1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowDown) {
        widget.onKeyboardMove?.call(0, 1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowLeft) {
        widget.onKeyboardMove?.call(-1, 0);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowRight) {
        widget.onKeyboardMove?.call(1, 0);
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  String _formatTimeRange(TimeGridEvent event) {
    final fmt = widget.use24HourFormat
        ? DateFormat.Hm(widget.localeName)
        : DateFormat.jm(widget.localeName);
    return '${fmt.format(event.start)} – ${fmt.format(event.end)}';
  }
}
