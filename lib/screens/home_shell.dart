import 'dart:async';

import 'package:bursa_app/screens/duties_screen.dart';
import 'package:bursa_app/screens/events/event_screen.dart';
import 'package:bursa_app/screens/laundry_screen.dart';
import 'package:bursa_app/screens/profile/profile_screen.dart';
import 'package:bursa_app/services/laundry/laundry_store.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/firestore_collections.dart';
import 'login_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentPageIdx = 0;
  final LaundryStore _laundryStore = LaundryStore();
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userSubscription;
  bool _kickedOut = false;

  @override
  void initState() {
    super.initState();
    _laundryStore.start();

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _userSubscription = FirebaseFirestore.instance
        .collection(FirestoreCollections.users)
        .doc(uid)
        .snapshots()
        .listen(
          (doc) {
            if (!doc.exists) _kickOut();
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
          EventScreen(),
          DutiesScreen(),
          LaundryScreen(store: _laundryStore),
          ProfileScreen(),
        ],
      ),
    );
  }

  Future<void> _kickOut() async {
    if (FirebaseAuth.instance.currentUser == null) return;

    if (_kickedOut) return;
    _kickedOut = true;
    await FirebaseAuth.instance.signOut();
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
