import 'dart:async';

import 'package:bursa_app/screens/admin_panel/laundry/machine_tile.dart';
import 'package:bursa_app/services/connectivity_service.dart';
import 'package:bursa_app/services/laundry/laundry_repository.dart';
import 'package:bursa_app/widgets/loading_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../constants.dart';
import '../../../models/live_list.dart';
import '../../../models/machine.dart';
import '../../../services/laundry/laundry_exception.dart';
import '../../../widgets/error_view.dart';
import '../../../widgets/info_view.dart';
import '../../../widgets/offline_banner.dart';
import 'machine_form_screen.dart';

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
        icon: Icon(Icons.add_outlined, size: 28),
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
                  message: "Połącz się z internetem, żeby zobaczyć urządzenia.",
                  bottomSpace: fabBottomSpace,
                );
              }
              if (data.fromCache) {
                return LoadingView(bottomSpace: fabBottomSpace);
              }
              return InfoView(
                icon: Icons.local_laundry_service_outlined,
                title: 'Brak urządzeń',
                message: 'Nie dodano jeszcze żadnego urządzenia.',
                bottomSpace: fabBottomSpace,
              );
            }

            final machines = data.items;

            return Column(
              children: [
                if (offline) OfflineBanner(),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 124),
                    children: [
                      for (var machine in machines) ...[
                        MachineTile(
                          machine: machine,
                          onDelete: () => _deleteMachine(machine),
                          onEdit: () => _openForm(machine),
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
    final colorScheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.highlight_remove_outlined,
          color: colorScheme.error,
          size: 32,
        ),
        title: Text('Usunąć: ${machine.name}?'),
        content: Text(
          "Urządzenie zniknie z listy. Historia zostanie zachowana.",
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
      await _repository.deleteMachine(machine);
      if (!mounted) return;
    } on LaundryException catch (e) {
      if (!mounted) return;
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
