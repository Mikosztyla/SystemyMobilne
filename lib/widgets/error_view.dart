import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/widgets/info_view.dart';

class ErrorView extends StatelessWidget {
  final String title;
  final String message;
  final Object? error;
  final double bottomSpace;

  const ErrorView({
    super.key,
    this.title = 'Coś poszło nie tak',
    this.message = 'Nie udało się pobrać danych. Sprawdź połączenie z internetem.',
    this.error,
    this.bottomSpace = 0,
  });

  @override
  Widget build(BuildContext context) {
    if (error != null) debugPrint('ErrorView: $error');
    return InfoView(
      icon: Icons.cloud_off_rounded,
      title: title,
      message: message,
      bottomSpace: bottomSpace,
    );
  }
}