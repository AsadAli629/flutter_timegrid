import 'package:material_ui/material_ui.dart';

/// Visual styling configuration for `TimeGridCalendar`.
@immutable
class TimeGridThemeData {
  /// Creates a [TimeGridThemeData] with optional color, spacing, and text
  /// style overrides.
  const TimeGridThemeData({
    this.primaryColor,
    this.backgroundColor,
    this.surfaceColor,
    this.headerBackgroundColor,
    this.gridLineColor,
    this.halfHourLineColor,
    this.todayHighlightColor,
    this.currentTimeIndicatorColor,
    this.selectionColor,
    this.dragGhostColor,
    this.eventDefaultColor,
    this.eventSpacing = 1.0,
    this.timeLabelWidth = 56.0,
    this.hourHeight,
    this.eventBorderRadius = const BorderRadius.all(Radius.circular(6)),
    this.headerTextStyle,
    this.dayHeaderTextStyle,
    this.timeLabelTextStyle,
    this.eventTitleTextStyle,
    this.eventSubtitleTextStyle,
  });

  /// Creates a [TimeGridThemeData] derived from a Material 3 [ThemeData],
  /// adapting automatically to light and dark color schemes.
  ///
  /// Uses `colorScheme.primaryContainer` and `colorScheme.onPrimaryContainer`
  /// for default event cards to maintain WCAG AA contrast.
  factory TimeGridThemeData.fromTheme(ThemeData theme) {
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    return TimeGridThemeData(
      primaryColor: scheme.primary,
      backgroundColor: scheme.surface,
      surfaceColor: scheme.surfaceContainerLow,
      headerBackgroundColor: scheme.surfaceContainerLow,
      gridLineColor: scheme.outlineVariant,
      halfHourLineColor: scheme.outlineVariant.withValues(alpha: 0.45),
      todayHighlightColor: scheme.primary,
      currentTimeIndicatorColor: scheme.error,
      selectionColor: scheme.primary.withValues(alpha: 0.16),
      dragGhostColor: scheme.primaryContainer.withValues(alpha: 0.7),
      eventDefaultColor: scheme.primaryContainer,
      headerTextStyle: textTheme.titleMedium?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      dayHeaderTextStyle: textTheme.labelMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      timeLabelTextStyle: textTheme.labelSmall?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      eventTitleTextStyle: textTheme.labelMedium?.copyWith(
        color: scheme.onPrimaryContainer,
        fontWeight: FontWeight.w600,
      ),
      eventSubtitleTextStyle: textTheme.labelSmall?.copyWith(
        color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
      ),
    );
  }

  /// Primary accent color used for highlights and focus borders.
  final Color? primaryColor;

  /// Main background color of the calendar grid.
  final Color? backgroundColor;

  /// Surface color for weekday headers and all-day strips.
  final Color? surfaceColor;

  /// Background color of the navigation header.
  final Color? headerBackgroundColor;

  /// Color of major hour divider lines.
  final Color? gridLineColor;

  /// Color of minor slot/half-hour divider lines.
  final Color? halfHourLineColor;

  /// Accent color used to highlight today's date.
  final Color? todayHighlightColor;

  /// Color of the current-time horizontal indicator line.
  final Color? currentTimeIndicatorColor;

  /// Highlight color for selected events or cells.
  final Color? selectionColor;

  /// Translucent fill color for the live drag-preview ghost.
  final Color? dragGhostColor;

  /// Default fill color for events without an explicit `TimeGridEvent.color`.
  final Color? eventDefaultColor;

  /// Horizontal and vertical inset spacing around event cards in pixels.
  final double eventSpacing;

  /// Width of the vertical time-label gutter in logical pixels.
  final double timeLabelWidth;

  /// Optional theme-level override for timeline hour height in logical pixels.
  final double? hourHeight;

  /// Corner radius applied to event cards.
  final BorderRadius eventBorderRadius;

  /// Text style for the main calendar header title.
  final TextStyle? headerTextStyle;

  /// Text style for weekday/date column headers.
  final TextStyle? dayHeaderTextStyle;

  /// Text style for hour labels in the time gutter.
  final TextStyle? timeLabelTextStyle;

  /// Text style for event titles.
  final TextStyle? eventTitleTextStyle;

  /// Text style for event time/location subtitles.
  final TextStyle? eventSubtitleTextStyle;

  /// Returns a copy of this theme with the specified properties replaced.
  TimeGridThemeData copyWith({
    Color? primaryColor,
    Color? backgroundColor,
    Color? surfaceColor,
    Color? headerBackgroundColor,
    Color? gridLineColor,
    Color? halfHourLineColor,
    Color? todayHighlightColor,
    Color? currentTimeIndicatorColor,
    Color? selectionColor,
    Color? dragGhostColor,
    Color? eventDefaultColor,
    double? eventSpacing,
    double? timeLabelWidth,
    double? hourHeight,
    BorderRadius? eventBorderRadius,
    TextStyle? headerTextStyle,
    TextStyle? dayHeaderTextStyle,
    TextStyle? timeLabelTextStyle,
    TextStyle? eventTitleTextStyle,
    TextStyle? eventSubtitleTextStyle,
  }) {
    return TimeGridThemeData(
      primaryColor: primaryColor ?? this.primaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      headerBackgroundColor:
          headerBackgroundColor ?? this.headerBackgroundColor,
      gridLineColor: gridLineColor ?? this.gridLineColor,
      halfHourLineColor: halfHourLineColor ?? this.halfHourLineColor,
      todayHighlightColor: todayHighlightColor ?? this.todayHighlightColor,
      currentTimeIndicatorColor:
          currentTimeIndicatorColor ?? this.currentTimeIndicatorColor,
      selectionColor: selectionColor ?? this.selectionColor,
      dragGhostColor: dragGhostColor ?? this.dragGhostColor,
      eventDefaultColor: eventDefaultColor ?? this.eventDefaultColor,
      eventSpacing: eventSpacing ?? this.eventSpacing,
      timeLabelWidth: timeLabelWidth ?? this.timeLabelWidth,
      hourHeight: hourHeight ?? this.hourHeight,
      eventBorderRadius: eventBorderRadius ?? this.eventBorderRadius,
      headerTextStyle: headerTextStyle ?? this.headerTextStyle,
      dayHeaderTextStyle: dayHeaderTextStyle ?? this.dayHeaderTextStyle,
      timeLabelTextStyle: timeLabelTextStyle ?? this.timeLabelTextStyle,
      eventTitleTextStyle: eventTitleTextStyle ?? this.eventTitleTextStyle,
      eventSubtitleTextStyle:
          eventSubtitleTextStyle ?? this.eventSubtitleTextStyle,
    );
  }

  /// Merges non-null fields of [other] on top of this theme.
  TimeGridThemeData merge(TimeGridThemeData? other) {
    if (other == null) return this;
    return copyWith(
      primaryColor: other.primaryColor,
      backgroundColor: other.backgroundColor,
      surfaceColor: other.surfaceColor,
      headerBackgroundColor: other.headerBackgroundColor,
      gridLineColor: other.gridLineColor,
      halfHourLineColor: other.halfHourLineColor,
      todayHighlightColor: other.todayHighlightColor,
      currentTimeIndicatorColor: other.currentTimeIndicatorColor,
      selectionColor: other.selectionColor,
      dragGhostColor: other.dragGhostColor,
      eventDefaultColor: other.eventDefaultColor,
      eventSpacing: other.eventSpacing,
      timeLabelWidth: other.timeLabelWidth,
      hourHeight: other.hourHeight,
      eventBorderRadius: other.eventBorderRadius,
      headerTextStyle: other.headerTextStyle,
      dayHeaderTextStyle: other.dayHeaderTextStyle,
      timeLabelTextStyle: other.timeLabelTextStyle,
      eventTitleTextStyle: other.eventTitleTextStyle,
      eventSubtitleTextStyle: other.eventSubtitleTextStyle,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TimeGridThemeData) return false;
    return other.primaryColor == primaryColor &&
        other.backgroundColor == backgroundColor &&
        other.surfaceColor == surfaceColor &&
        other.headerBackgroundColor == headerBackgroundColor &&
        other.gridLineColor == gridLineColor &&
        other.halfHourLineColor == halfHourLineColor &&
        other.todayHighlightColor == todayHighlightColor &&
        other.currentTimeIndicatorColor == currentTimeIndicatorColor &&
        other.selectionColor == selectionColor &&
        other.dragGhostColor == dragGhostColor &&
        other.eventDefaultColor == eventDefaultColor &&
        other.eventSpacing == eventSpacing &&
        other.timeLabelWidth == timeLabelWidth &&
        other.hourHeight == hourHeight &&
        other.eventBorderRadius == eventBorderRadius &&
        other.headerTextStyle == headerTextStyle &&
        other.dayHeaderTextStyle == dayHeaderTextStyle &&
        other.timeLabelTextStyle == timeLabelTextStyle &&
        other.eventTitleTextStyle == eventTitleTextStyle &&
        other.eventSubtitleTextStyle == eventSubtitleTextStyle;
  }

  @override
  int get hashCode => Object.hashAll([
    primaryColor,
    backgroundColor,
    surfaceColor,
    headerBackgroundColor,
    gridLineColor,
    halfHourLineColor,
    todayHighlightColor,
    currentTimeIndicatorColor,
    selectionColor,
    dragGhostColor,
    eventDefaultColor,
    eventSpacing,
    timeLabelWidth,
    hourHeight,
    eventBorderRadius,
    headerTextStyle,
    dayHeaderTextStyle,
    timeLabelTextStyle,
    eventTitleTextStyle,
    eventSubtitleTextStyle,
  ]);
}
