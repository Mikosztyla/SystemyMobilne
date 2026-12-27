import 'dart:async';

import 'package:bursa_app/screens/admin_panel/laundry/machine_tile.dart';
import 'package:bursa_app/services/connectivity_service.dart';
import 'package:bursa_app/services/laundry/laundry_repository.dart';
import 'package:bursa_app/widgets/loading_view.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/constants.dart';
import 'package:bursa_app/models/live_list.dart';
import 'package:bursa_app/models/machine.dart';
import 'package:bursa_app/services/laundry/laundry_exception.dart';
import 'package:bursa_app/widgets/confirm_delete_dialog.dart';
import 'package:bursa_app/widgets/error_view.dart';
import 'package:bursa_app/widgets/info_view.dart';
import 'package:bursa_app/widgets/offline_banner.dart';
import 'package:bursa_app/screens/admin_panel/laundry/machine_form_screen.dart';

class AdminLaundryScreen extends StatefulWidget {
  const AdminLaundryScreen({super.key});

  @override
  State<AdminLaundryScreen> createState() => _AdminLaundryScreenState();
}

class _AdminLaundryScreenState extends State<AdminLaundryScreen> {
  final _repository = LaundryRepository();
  late final Stream<LiveList<Machine>> _machineStream = _repository
      .watchMachines();
  late final Timer _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Zarządzaj pralnią")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(null),
        icon: const Icon(Icons.add_outlined, size: 28),
        label: Text(
          "Dodaj urządzenie",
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
        builder: (context, _) => StreamBuilder<LiveList<Machine>>(
          stream: _machineStream,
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
                  message: "Połącz się z internetem, żeby zobaczyć urządzenia.",
                  bottomSpace: fabBottomSpace,
                );
              }
              if (data.fromCache) {
                return const LoadingView(bottomSpace: fabBottomSpace);
              }
              return const InfoView(
                icon: Icons.local_laundry_service_outlined,
                title: 'Brak urządzeń',
                message: 'Nie dodano jeszcze żadnego urządzenia.',
                bottomSpace: fabBottomSpace,
              );
            }

            final machines = data.items;

            return Column(
              children: [
                if (offline) const OfflineBanner(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 124),
                    children: [
                      for (var machine in machines) ...[
                        MachineTile(
                          machine: machine,
                          onDelete: () => _deleteMachine(machine),
                          onEdit: () => _openForm(machine),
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

  Future<void> _openForm(Machine? machine) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MachineFormScreen(machine: machine),
        fullscreenDialog: true,
      ),
    );

    if (saved != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          machine == null ? 'Dodano nowe urządzenie' : 'Zapisano zmiany',
        ),
      ),
    );
  }

  Future<void> _deleteMachine(Machine machine) async {
    final confirmed = await confirmDelete(
      context,
      title: "Usunąć: ${machine.name}?",
      message: "Urządzenie zniknie z listy. Historia zostanie zachowana.",
    );
    if (!confirmed) return;

    String? errorMessage;
    try {
      await _repository.deleteMachine(machine);
    } on LaundryException catch (e) {
      errorMessage = e.message;
    }

    if (!mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Usunięto urządzenie ${machine.name}")),
      );
    }
  }
}
