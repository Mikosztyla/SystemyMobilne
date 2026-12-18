import 'package:material_ui/material_ui.dart';

class UserAvatar extends StatelessWidget {
  final String initials;
  final double size;
  final Color? textColor;
  final Color? backgroundColor;

  const UserAvatar({
    super.key,
    required this.initials,
    required this.size,
    this.textColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return CircleAvatar(
      radius: size,
      backgroundColor: backgroundColor ?? colorScheme.primary,
      child: Text(
        initials,
        style: textTheme.bodyMedium?.copyWith(
          color: textColor ?? colorScheme.onPrimary,
          fontSize: 0.75 * size,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
