import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/models/machine.dart';
import 'package:bursa_app/screens/laundry/status_chip.dart';

final priceFormat = NumberFormat.currency(
  locale: 'pl',
  symbol: 'zł',
  decimalDigits: 2,
);

class MachineTile extends StatelessWidget {
  final Machine machine;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const MachineTile({
    super.key,
    required this.machine,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final status = machine.statusAt(DateTime.now());

    return ListTile(
      tileColor: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: const Icon(Icons.local_laundry_service_outlined, size: 32),
      title: Text(
        machine.name,
        style: textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: colorScheme.onSurface,
        ),
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  machine.place,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  priceFormat.format(machine.priceGrosze / 100),
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (status != MachineStatus.free) ...[
            const SizedBox(width: 8),
            StatusChip(status: status),
          ],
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
          Visibility(
            visible: !machine.isBusyAt(DateTime.now()),
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_forever_outlined),
              color: colorScheme.error,
              iconSize: 24,
              tooltip: "Usuń",
            ),
          ),
        ],
      ),
    );
  }
}
