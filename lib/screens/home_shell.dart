import 'dart:async';

import 'package:bursa_app/screens/duties_screen.dart';
import 'package:bursa_app/screens/events/event_screen.dart';
import 'package:bursa_app/screens/laundry_screen.dart';
import 'package:bursa_app/screens/profile/profile_screen.dart';
import 'package:bursa_app/services/laundry/laundry_store.dart';
import 'package:bursa_app/services/resident/resident_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/services/auth/auth_service.dart';
import 'package:bursa_app/screens/login_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentPageIdx = 0;
  final LaundryStore _laundryStore = LaundryStore();
  StreamSubscription<bool>? _userSubscription;
  bool _kickedOut = false;
  final _repository = ResidentRepository();
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _laundryStore.start();

    final uid = _auth.currentUid;
    if (uid == null) return;
    _userSubscription = _repository
        .watchUserExists(uid)
        .listen(
          (exists) {
            if (!exists) _kickOut();
          },
          onError: (Object e) {
            if (e is FirebaseException && e.code == 'permission-denied') {
              _kickOut();
            } else {
              debugPrint('Nasłuch użytkownika: $e');
            }
          },
        );
  }

  @override
  void dispose() {
    _laundryStore.dispose();
    _userSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int idx) {
          setState(() {
            _currentPageIdx = idx;
          });
        },
        backgroundColor: colorScheme.surfaceContainer,
        selectedIndex: _currentPageIdx,
        destinations: const <Widget>[
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            label: "Wydarzenia",
          ),
          NavigationDestination(
            icon: Icon(Icons.cleaning_services_outlined),
            label: "Dyżury",
          ),
          NavigationDestination(
            icon: Icon(Icons.local_laundry_service_outlined),
            label: "Pralnia",
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            label: "Profil",
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentPageIdx,
        children: [
          const EventScreen(),
          const DutiesScreen(),
          LaundryScreen(store: _laundryStore),
          const ProfileScreen(),
        ],
      ),
    );
  }

  Future<void> _kickOut() async {
    if (!_auth.isLoggedIn) return;

    if (_kickedOut) return;
    _kickedOut = true;
    await _auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(
          message:
              'Twoje konto zostało usunięte. Skontaktuj się z administratorem.',
        ),
      ),
      (route) => false,
    );
  }
}
