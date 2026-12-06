import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../widgets/glass_card.dart';

/// Result returned from [showEventEditor].
class EventEditorResult {
  /// Creates an [EventEditorResult].
  const EventEditorResult({this.event, this.deleted = false});

  /// Created or updated event, or `null` if deleted.
  final TimeGridEvent? event;

  /// Whether the user requested deletion of the existing event.
  final bool deleted;
}

/// Shows a glassmorphic create/edit dialog on wide screens or a draggable
/// bottom sheet on phones.
Future<EventEditorResult?> showEventEditor(
  BuildContext context, {
  TimeGridEvent? existing,
  required DateTime initialStart,
  required DateTime initialEnd,
  required String newId,
}) {
  final isWide = MediaQuery.sizeOf(context).width >= 600;
  final form = _EventEditorForm(
    existing: existing,
    initialStart: initialStart,
    initialEnd: initialEnd,
    newId: newId,
  );

  if (isWide) {
    return showDialog<EventEditorResult>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: GlassCard(padding: const EdgeInsets.all(20), child: form),
        ),
      ),
    );
  }

  return showModalBottomSheet<EventEditorResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, scrollController) => Padding(
        padding: EdgeInsets.only(
          left: 12,
          right: 12,
          bottom: MediaQuery.viewInsetsOf(ctx).bottom + 12,
        ),
        child: GlassCard(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            controller: scrollController,
            child: form,
          ),
        ),
      ),
    ),
  );
}

class _EventEditorForm extends StatefulWidget {
  const _EventEditorForm({
    this.existing,
    required this.initialStart,
    required this.initialEnd,
    required this.newId,
  });

  final TimeGridEvent? existing;
  final DateTime initialStart;
  final DateTime initialEnd;
  final String newId;

  @override
  State<_EventEditorForm> createState() => _EventEditorFormState();
}

class _EventEditorFormState extends State<_EventEditorForm> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _descCtrl;
  late DateTime _date;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late bool _isAllDay;
  late Color _color;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _locationCtrl = TextEditingController(text: e?.location ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    final s = e?.start ?? widget.initialStart;
    final end = e?.end ?? widget.initialEnd;
    _date = DateTime(s.year, s.month, s.day);
    _startTime = TimeOfDay(hour: s.hour, minute: s.minute);
    _endTime = TimeOfDay(hour: end.hour, minute: end.minute);
    _isAllDay = e?.isAllDay ?? false;
    _color = e?.color ?? AppTheme.eventPalette.first;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
        _errorText = null;
      });
    }
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _errorText = 'Please enter an event title.');
      return;
    }

    final DateTime start;
    final DateTime end;
    if (_isAllDay) {
      start = DateTime(_date.year, _date.month, _date.day);
      end = DateTime(_date.year, _date.month, _date.day + 1);
    } else {
      start = DateTime(
        _date.year,
        _date.month,
        _date.day,
        _startTime.hour,
        _startTime.minute,
      );
      end = DateTime(
        _date.year,
        _date.month,
        _date.day,
        _endTime.hour,
        _endTime.minute,
      );
      if (!end.isAfter(start)) {
        setState(() => _errorText = 'End time must be after start time.');
        return;
      }
    }

    final loc = _locationCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    final event = TimeGridEvent(
      id: widget.existing?.id ?? widget.newId,
      title: title,
      start: start,
      end: end,
      isAllDay: _isAllDay,
      color: _color,
      location: loc.isEmpty ? null : loc,
      description: desc.isEmpty ? null : desc,
    );
    Navigator.of(context).pop(EventEditorResult(event: event));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateText = DateFormat.yMMMEd().format(_date);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.existing == null ? 'New Event' : 'Edit Event',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey<String>('editor_title_field'),
          controller: _titleCtrl,
          decoration: const InputDecoration(
            labelText: 'Title',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        SwitchListTile.adaptive(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: const Text('All-day'),
          value: _isAllDay,
          onChanged: (v) => setState(() {
            _isAllDay = v;
            _errorText = null;
          }),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.calendar_today_rounded, size: 16),
              label: Text(dateText),
              onPressed: _pickDate,
            ),
            if (!_isAllDay) ...[
              ActionChip(
                avatar: const Icon(Icons.access_time_rounded, size: 16),
                label: Text(_startTime.format(context)),
                onPressed: () => _pickTime(true),
              ),
              ActionChip(
                avatar: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(_endTime.format(context)),
                onPressed: () => _pickTime(false),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final c in AppTheme.eventPalette)
              GestureDetector(
                onTap: () => setState(() => _color = c),
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: c,
                  child: _color.toARGB32() == c.toARGB32()
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _locationCtrl,
          decoration: const InputDecoration(
            labelText: 'Location',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _descCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(),
          ),
        ),
        if (_errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorText!,
            style: TextStyle(color: scheme.error, fontWeight: FontWeight.w600),
          ),
        ],
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (widget.existing != null) ...[
              TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .pop(const EventEditorResult(deleted: true)),
                child: Text('Delete', style: TextStyle(color: scheme.error)),
              ),
              const Spacer(),
            ],
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const ValueKey<String>('editor_save_button'),
              onPressed: _save,
              child: const Text('Save'),
            ),
          ],
        ),
      ],
    );
  }
}
