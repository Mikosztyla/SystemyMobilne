import 'dart:async';

import 'package:bursa_app/screens/admin_panel/residents/resident_form_screen.dart';
import 'package:bursa_app/screens/admin_panel/residents/resident_tile.dart';
import 'package:bursa_app/services/connectivity_service.dart';
import 'package:bursa_app/services/resident/resident_repository.dart';
import 'package:bursa_app/widgets/loading_view.dart';
import 'package:bursa_app/widgets/offline_banner.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/constants.dart';
import 'package:bursa_app/models/app_user.dart';
import 'package:bursa_app/models/live_list.dart';
import 'package:bursa_app/services/resident/resident_exception.dart';
import 'package:bursa_app/widgets/confirm_delete_dialog.dart';
import 'package:bursa_app/widgets/error_view.dart';
import 'package:bursa_app/widgets/info_view.dart';
import 'package:bursa_app/screens/admin_panel/residents/floor_header.dart';

class AdminResidentsScreen extends StatefulWidget {
  const AdminResidentsScreen({super.key});

  @override
  State<AdminResidentsScreen> createState() => _AdminResidentsScreenState();
}

class _AdminResidentsScreenState extends State<AdminResidentsScreen> {
  late Stream<LiveList<AppUser>> _userStream;
  late final Timer _refreshTimer;
  final _repository = ResidentRepository();

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {});
    });
    _userStream = _repository.watchResidents();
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
        icon: const Icon(Icons.person_add_alt_outlined, size: 28),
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
              return const LoadingView(bottomSpace: fabBottomSpace);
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
                return const LoadingView(bottomSpace: fabBottomSpace);
              }
              return const InfoView(
                icon: Icons.group_outlined,
                title: 'Brak mieszkanek',
                message: 'Dodaj pierwszą mieszkankę.',
                bottomSpace: fabBottomSpace,
              );
            }

            final users = data.items;

            return Column(
              children: [
                if (offline) const OfflineBanner(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 124),
                    children: [
                      for (var i = 0; i < users.length; i++) ...[
                        if (i == 0 || users[i].floor != users[i - 1].floor) ...[
                          const SizedBox(height: 4),
                          FloorHeader(
                            floor: users[i].floorLabel,
                            residentsNumber: users
                                .where((u) => u.floor == users[i].floor)
                                .length,
                          ),
                          const SizedBox(height: 8),
                        ],
                        ResidentTile(
                          user: users[i],
                          onDelete: () => _deleteUser(users[i]),
                          onEdit: () => _openForm(users[i]),
                        ),
                        const SizedBox(height: 4),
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
    final confirmed = await confirmDelete(
      context,
      title: "Usunąć: ${user.name} ${user.surname}?",
      message: "Ta osoba straci dostęp do aplikacji.",
    );
    if (!confirmed) return;

    String? errorMessage;
    try {
      await _repository.deleteResident(user);
    } on ResidentException catch (e) {
      errorMessage = e.message;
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
