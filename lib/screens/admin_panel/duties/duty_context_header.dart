import 'package:material_ui/material_ui.dart';

import '../../utils/date_utils.dart';
import '../../utils/room_utils.dart';

class DutyContextHeader extends StatelessWidget {
  final DateTime weekStart;
  final int floor;

  const DutyContextHeader({required this.weekStart, required this.floor});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final style = textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.date_range_outlined, size: 20, color: colorScheme.primary),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              formatWeek(weekStart, addDays(weekStart, 6)),
              style: style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 20),
          Text(floorName(floor), style: style),
        ],
      ),
    );
  }
}