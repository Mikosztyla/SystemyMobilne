import 'package:bursa_app/utils/room_utils.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/models/duty.dart';
import 'package:bursa_app/theme/duty_colors.dart';

class DutyTileAdmin extends StatelessWidget {
  final Duty duty;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const DutyTileAdmin({
    super.key,
    required this.duty,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dutyColors = Theme.of(context)
        .extension<DutyColors>()!
        .forType(duty.type);

    return ListTile(
      tileColor: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: dutyColors.background,
          shape: BoxShape.circle,
        ),
        child: Icon(duty.type.icon, size: 30, color: dutyColors.foreground),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            duty.type.label,
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: colorScheme.onSurface,
            ),
          ),
          Text(
            formatRooms(duty.roomNumbers),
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
