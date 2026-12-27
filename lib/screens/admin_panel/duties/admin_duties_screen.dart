import 'package:bursa_app/screens/admin_panel/duties/duty_tile_admin.dart';
import 'package:bursa_app/screens/events/week_panel.dart';
import 'package:bursa_app/screens/utils/date_utils.dart';
import 'package:bursa_app/services/connectivity_service.dart';
import 'package:bursa_app/services/duty/duty_repository.dart';
import 'package:bursa_app/widgets/loading_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../constants.dart';
import '../../../models/duty.dart';
import '../../../models/live_list.dart';
import '../../../services/duty/duty_exception.dart';
import '../../../widgets/error_view.dart';
import '../../../widgets/info_view.dart';
import '../../../widgets/offline_banner.dart';
import 'duty_form_screen.dart';

class AdminDutiesScreen extends StatefulWidget {
  const AdminDutiesScreen({super.key});

  @override
  State<AdminDutiesScreen> createState() => _AdminDutiesScreenState();
}

class _AdminDutiesScreenState extends State<AdminDutiesScreen> {
  DateTime _weekStart = startOfWeek(DateTime.now());
  int _floor = 1;
  final _repository = DutyRepository();
  List<Duty> duties = [];
  late Stream<LiveList<Duty>> _dutyStream = _repository.watchWeek(
    _weekStart,
    _floor,
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Zarządzaj dyżurami")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(null),
        icon: Icon(Icons.add_outlined, size: 28),
        label: Text(
          "Dodaj dyżur",
          style: textTheme.titleLarge?.copyWith(
            fontSize: 18,
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),

      body: Column(
        children: [
          SizedBox(height: 8),
          WeekPanel(
            leftClick: () => _reload(-7, _floor),
            rightClick: () => _reload(7, _floor),
            startDate: _weekStart,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text("I piętro")),
                ButtonSegment(value: 2, label: Text("II piętro")),
                ButtonSegment(value: 3, label: Text("III piętro")),
                ButtonSegment(value: 4, label: Text("IV piętro")),
              ],
              selected: {_floor},
              onSelectionChanged: (Set<int> selection) =>
                  _reload(0, selection.first),
              showSelectedIcon: false,
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: ConnectivityService.instance,
              builder: (context, _) => StreamBuilder<LiveList<Duty>>(
                key: ValueKey('$_weekStart-$_floor'),
                stream: _dutyStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return LoadingView(bottomSpace: fabBottomSpace);
                  }
                  if (snapshot.hasError) {
                    return ErrorView(
                      error: snapshot.error,
                      bottomSpace: fabBottomSpace,
                    );
                  }

                  final data = snapshot.data!;
                  duties = data.items;
                  final offline = ConnectivityService.instance.isOffline;

                  if (data.items.isEmpty) {
                    if (offline) {
                      return const ErrorView(
                        title: "Jesteś offline",
                        message: "Połącz się z internetem, żeby zobaczyć przydzielone dyżury.",
                        bottomSpace: fabBottomSpace,
                      );
                    }
                    if (data.fromCache) {
                      return LoadingView(bottomSpace: fabBottomSpace);
                    }
                    return InfoView(
                      icon: Icons.assignment_ind_outlined,
                      title: 'Brak dyżurów w tym tygodniu',
                      message: 'Przydziel dyżury, aby mieszkanki zobaczyły swój grafik.',
                      bottomSpace: fabBottomSpace,
                    );
                  }

                  return Column(
                    children: [
                      if (offline) OfflineBanner(),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 124),
                          children: [
                            for (var i = 0; i < duties.length; i++) ...[
                              DutyTileAdmin(
                                duty: duties[i],
                                onEdit: () => _openForm(duties[i]),
                                onDelete: () => _deleteEvent(duties[i]),
                              ),
                              SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _reload(int days, int newFloor) {
    setState(() {
      _weekStart = addDays(_weekStart, days);
      _floor = newFloor;
      _dutyStream = _repository.watchWeek(_weekStart, _floor);
    });
  }

  Future<void> _openForm(Duty? duty) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DutyFormScreen(
          duty: duty,
          floor: _floor,
          weekStart: _weekStart,
          duties: duties,
        ),
        fullscreenDialog: true,
      ),
    );

    if (saved != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(duty == null ? 'Dodano nowy dyżur' : 'Zapisano zmiany'),
      ),
    );
  }

  Future<void> _deleteEvent(Duty duty) async {
    final colorScheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.highlight_remove_outlined,
          color: colorScheme.error,
          size: 32,
        ),
        title: Text("Usunąć dyżur: ${duty.type.label}"),
        content: Text(
          "Przydział zostanie usunięty",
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
      await _repository.deleteDuty(duty);
      if (!mounted) return;
    } on DutyException catch (e) {
      if (!mounted) return;
      errorMessage = e.message;
    }

    if (!mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Usunięto dyżur ${duty.type.label}")),
      );
    }
  }
}
