import 'package:material_ui/material_ui.dart';

class LoadingView extends StatelessWidget {
  final double bottomSpace;

  const LoadingView({super.key, this.bottomSpace = 0});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpace),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}
