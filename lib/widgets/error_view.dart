import 'package:material_ui/material_ui.dart';

import 'info_view.dart';

class ErrorView extends StatelessWidget {
  final String title;
  final String message;
  final Object? error;

  const ErrorView({
    super.key,
    this.title = 'Coś poszło nie tak',
    this.message = 'Nie udało się pobrać danych. Sprawdź połączenie z internetem.',
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    if (error != null) debugPrint('ErrorView: $error');
    return InfoView(
      icon: Icons.cloud_off_rounded,
      title: title,
      message: message,
    );
  }
}