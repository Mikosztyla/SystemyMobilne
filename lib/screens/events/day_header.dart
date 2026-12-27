import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/utils/date_utils.dart';

class DayHeader extends StatelessWidget {
  final DateTime date;
  final bool _showYear;

  const DayHeader({super.key, required this.date, this._showYear = false});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final formatter = _showYear
        ? DateFormat("EEEE · d MMM yyyy", "pl")
        : DateFormat("EEEE · d MMM", "pl");

    return Text(
      (isToday(date) ? "DZIŚ · " : "") + formatter.format(date).toUpperCase(),
      style: textTheme.headlineMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: isToday(date)
            ? colorScheme.primary
            : colorScheme.onSurfaceVariant,
      ),
    );
  }
}
