import 'package:bursa_app/screens/home_shell.dart';
import 'package:bursa_app/screens/login_screen.dart';
import 'package:bursa_app/services/auth/auth_service.dart';
import 'package:bursa_app/services/connectivity_service.dart';
import 'package:bursa_app/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ConnectivityService.instance.init();
  await initializeDateFormatting('pl');
  final isLoggedIn = await AuthService().restoreSession();
  runApp(BursaApp(isLoggedIn: isLoggedIn));
}

class BursaApp extends StatelessWidget {
  const BursaApp({super.key, this.isLoggedIn = false});

  final bool isLoggedIn;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('pl'),
      supportedLocales: const [Locale('pl')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      title: "BursApp",
      theme: AppTheme.light(),
      home: isLoggedIn ? const HomeShell() : const LoginScreen(),
    );
  }
}
