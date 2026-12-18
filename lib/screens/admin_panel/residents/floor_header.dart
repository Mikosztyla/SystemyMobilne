import 'package:bursa_app/screens/utils/polish_language_utils.dart';
import 'package:material_ui/material_ui.dart';

class FloorHeader extends StatelessWidget {
  final String floor;
  final int residentsNumber;

  const FloorHeader({super.key, required this.floor, required this.residentsNumber});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Text("$floor · ${peopleCount(residentsNumber)}",
      style: textTheme.headlineMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}