import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/models/event.dart';
import 'package:bursa_app/theme/event_colors.dart';

class EventTileAdmin extends StatelessWidget {
  final Event event;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const EventTileAdmin({
    super.key,
    required this.event,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final eventColors = Theme.of(context)
        .extension<EventColors>()!
        .forType(event.type);

    return ListTile(
      tileColor: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: eventColors.background,
          shape: BoxShape.circle,
        ),
        child: Icon(event.type.icon, size: 30, color: eventColors.foreground),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.type.label,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: eventColors.foreground,
            ),
          ),
          Text(
            event.title,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: colorScheme.onSurface,
            ),
          ),
          Text(
            event.timeRange,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            color: colorScheme.primary,
            iconSize: 24,
            tooltip: "Edytuj",
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_forever_outlined),
            color: colorScheme.error,
            iconSize: 24,
            tooltip: "Usuń",
          ),
        ],
      ),
    );
  }
}
