import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../widgets/glass_card.dart';

/// Action returned from [showEventDetailsPopover].
enum EventDetailsAction { edit, delete }

/// Shows event details in a glassmorphic dialog (desktop/tablet) or bottom
/// sheet (phone).
Future<EventDetailsAction?> showEventDetailsPopover(
  BuildContext context, {
  required TimeGridEvent event,
  required Locale locale,
  required bool use24h,
}) {
  final isWide = MediaQuery.sizeOf(context).width >= 600;
  final body = _EventDetailsContent(
    event: event,
    locale: locale,
    use24h: use24h,
  );

  if (isWide) {
    return showDialog<EventDetailsAction>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: GlassCard(padding: const EdgeInsets.all(20), child: body),
        ),
      ),
    );
  }

  return showModalBottomSheet<EventDetailsAction>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.all(12),
      child: GlassCard(padding: const EdgeInsets.all(20), child: body),
    ),
  );
}

class _EventDetailsContent extends StatelessWidget {
  const _EventDetailsContent({
    required this.event,
    required this.locale,
    required this.use24h,
  });

  final TimeGridEvent event;
  final Locale locale;
  final bool use24h;

  @override
  Widget build(BuildContext context) {
    final tag = locale.toLanguageTag();
    final dateFmt = DateFormat.yMMMEd(tag);
    final timeFmt = use24h ? DateFormat.Hm(tag) : DateFormat.jm(tag);
    final color = event.color ?? AppTheme.eventPalette.first;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final timeLabel = event.isAllDay
        ? '${dateFmt.format(event.start)} (All day)'
        : '${dateFmt.format(event.start)} • '
              '${timeFmt.format(event.start)} – ${timeFmt.format(event.end)}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                event.title,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 18,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(timeLabel, style: textTheme.bodyMedium)),
          ],
        ),
        if (event.location != null && event.location!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(event.location!, style: textTheme.bodyMedium),
              ),
            ],
          ),
        ],
        if (event.description != null && event.description!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            event.description!,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(EventDetailsAction.delete),
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
              label: Text('Delete', style: TextStyle(color: scheme.error)),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).pop(EventDetailsAction.edit),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit'),
            ),
          ],
        ),
      ],
    );
  }
}
