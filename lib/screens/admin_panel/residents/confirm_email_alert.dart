import 'package:material_ui/material_ui.dart';

class ConfirmEmailDialog extends StatelessWidget {
  final String email;

  const ConfirmEmailDialog({super.key, required this.email});

  static Future<bool> show(BuildContext context, String email) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmEmailDialog(email: email),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      icon: const Icon(Icons.person_add_outlined, size: 32),
      title: const Text('Wysłać zaproszenie?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sprawdź, czy adres jest poprawny. Nie da się go później zmienić',
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              email,
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Popraw"),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            minimumSize: const Size(64, 40),
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text("Wyślij"),
        ),
      ],
    );
  }
}
