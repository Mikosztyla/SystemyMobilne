import 'package:material_ui/material_ui.dart';

Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(
        Icons.highlight_remove_outlined,
        color: Theme.of(dialogContext).colorScheme.error,
        size: 32,
      ),
      title: Text(title),
      content: Text(message, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Anuluj'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            minimumSize: const Size(64, 40),
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Usuń'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
