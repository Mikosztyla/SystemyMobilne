import 'package:bursa_app/screens/admin_panel/residents/resident_form_screen.dart';
import 'package:bursa_app/screens/admin_panel/residents/resident_tile.dart';
import 'package:bursa_app/services/connectivity_service.dart';
import 'package:bursa_app/widgets/loading_view.dart';
import 'package:bursa_app/widgets/offline_banner.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:async';

import '../../../constants.dart';
import '../../../models/app_user.dart';
import '../../../models/firestore_collections.dart';
import '../../../models/live_list.dart';
import '../../../widgets/error_view.dart';
import '../../../widgets/info_view.dart';
import 'floor_header.dart';

class AdminResidentsScreen extends StatefulWidget {
  const AdminResidentsScreen({super.key});

  @override
  State<AdminResidentsScreen> createState() => _AdminResidentsScreenState();
}

class _AdminResidentsScreenState extends State<AdminResidentsScreen> {
  late Stream<LiveList<AppUser>> _userStream;
  late final Timer _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {});
    });
    _userStream = _loadUsers();
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Zarządzaj mieszkankami")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(null),
        icon: Icon(Icons.person_add_alt_outlined, size: 28),
        label: Text(
          "Dodaj osobę",
          style: textTheme.titleLarge?.copyWith(
            fontSize: 18,
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      body: ListenableBuilder(
        listenable: ConnectivityService.instance,
        builder: (context, _) => StreamBuilder<LiveList<AppUser>>(
          stream: _userStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return LoadingView(bottomSpace: fabBottomSpace);
            }
            if (snapshot.hasError) {
              return ErrorView(
                error: snapshot.error,
                bottomSpace: fabBottomSpace,
              );
            }

            final data = snapshot.data!;
            final offline = ConnectivityService.instance.isOffline;

            if (data.items.isEmpty) {
              if (offline) {
                return const ErrorView(
                  title: "Jesteś offline",
                  message: "Połącz się z internetem, żeby zobaczyć mieszkanki.",
                  bottomSpace: fabBottomSpace,
                );
              }
              if (data.fromCache) {
                return LoadingView(bottomSpace: fabBottomSpace);
              }
              return const InfoView(
                icon: Icons.group_outlined,
                title: 'Brak mieszkanek',
                message: 'Dodaj pierwszą mieszkankę.',
                bottomSpace: fabBottomSpace,
              );
            }

            final users = data.items;
            _sortUsers(users);

            return Column(
              children: [
                if (offline) OfflineBanner(),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 124),
                    children: [
                      for (var i = 0; i < users.length; i++) ...[
                        if (i == 0 || users[i].floor != users[i - 1].floor) ...[
                          SizedBox(height: 4),
                          FloorHeader(
                            floor: users[i].floorLabel,
                            residentsNumber: users
                                .where((u) => u.floor == users[i].floor)
                                .length,
                          ),
                          SizedBox(height: 8),
                        ],
                        ResidentTile(
                          user: users[i],
                          onDelete: () => _deleteUser(users[i]),
                          onEdit: () => _openForm(users[i]),
                        ),
                        SizedBox(height: 4),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Stream<LiveList<AppUser>> _loadUsers() {
    return FirebaseFirestore.instance
        .collection(FirestoreCollections.users)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) {
          final users = <AppUser>[];
          for (final doc in snapshot.docs) {
            try {
              users.add(AppUser.fromMap(doc.data(), doc.id));
            } catch (e) {
              debugPrint("Pominięto mieszkankę ${doc.id} - złe dane $e");
            }
          }
          return (items: users, fromCache: snapshot.metadata.isFromCache);
        });
  }

  void _sortUsers(List<AppUser> users) {
    users.sort((a, b) {
      final byFloor = a.floor.compareTo(b.floor);
      if (byFloor != 0) return byFloor;

      final byRoom = a.roomNumber.compareTo(b.roomNumber);
      if (byRoom != 0) return byRoom;

      final bySurname = a.surname.compareTo(b.surname);
      if (bySurname != 0) return bySurname;

      return a.name.compareTo(b.name);
    });
  }

  Future<void> _openForm(AppUser? user) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ResidentFormScreen(user: user),
        fullscreenDialog: true,
      ),
    );

    if (saved != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          user == null ? 'Dodano nową mieszkankę' : 'Zapisano zmiany',
        ),
      ),
    );
  }

  Future<void> _deleteUser(AppUser user) async {
    final colorScheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.person_remove_outlined,
          color: colorScheme.error,
          size: 32,
        ),
        title: Text('Usunąć: ${user.name} ${user.surname}?'),
        content: Text(
          "Ta osoba straci dostęp do aplikacji.",
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Anuluj'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
              minimumSize: const Size(64, 40),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Usuń'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    String? errorMessage;
    try {
      await FirebaseFirestore.instance
          .collection(FirestoreCollections.users)
          .doc(user.id)
          .delete();
    } on FirebaseException catch (_) {
      errorMessage = "Nie udało się usunąć osoby. Spróbuj ponownie.";
    }

    if (!mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Usunięto: ${user.name} ${user.surname}")),
      );
    }
  }
}
