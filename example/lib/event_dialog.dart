import 'package:flutter_timegrid/flutter_timegrid.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a create/edit dialog for a [TimeGridEvent].
Future<TimeGridEvent?> showEventEditorDialog(
  BuildContext context, {
  TimeGridEvent? existing,
  required DateTime initialStart,
  required DateTime initialEnd,
  required String newId,
}) {
  final titleController = TextEditingController(
    text: existing?.title ?? 'New Event',
  );
  final locationController = TextEditingController(
    text: existing?.location ?? '',
  );
  var selectedColor = existing?.color ?? Colors.blue.shade200;

  final palette = <Color>[
    Colors.blue.shade200,
    Colors.teal.shade200,
    Colors.orange.shade200,
    const Color(0xFF1A237E),
    Colors.purple.shade200,
  ];

  return showDialog<TimeGridEvent>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(existing == null ? 'Create Event' : 'Edit Event'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in palette)
                      GestureDetector(
                        onTap: () => setDialogState(() => selectedColor = c),
                        child: CircleAvatar(
                          radius: 14,
                          backgroundColor: c,
                          child: selectedColor == c
                              ? const Icon(Icons.check, size: 16)
                              : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final title = titleController.text.trim().isEmpty
                      ? 'Untitled'
                      : titleController.text.trim();
                  final loc = locationController.text.trim();
                  final result = existing != null
                      ? existing.copyWith(
                          title: title,
                          location: loc.isEmpty ? null : loc,
                          color: selectedColor,
                        )
                      : TimeGridEvent(
                          id: newId,
                          title: title,
                          start: initialStart,
                          end: initialEnd,
                          location: loc.isEmpty ? null : loc,
                          color: selectedColor,
                        );
                  Navigator.of(context).pop(result);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );
}
