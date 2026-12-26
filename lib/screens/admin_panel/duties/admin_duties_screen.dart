import 'package:bursa_app/screens/admin_panel/duties/duty_tile_admin.dart';
import 'package:bursa_app/screens/events/week_panel.dart';
import 'package:bursa_app/screens/utils/date_utils.dart';
import 'package:bursa_app/services/duty/duty_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/duty.dart';
import '../../../services/duty/duty_exception.dart';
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
  late Stream<List<Duty>> _dutyStream = _repository.watchWeek(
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
            child: StreamBuilder(
              key: ValueKey('$_weekStart-$_floor'),
              stream: _dutyStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return Center(
                    child: CircularProgressIndicator(),
                  ); // TODO - co robimy w trakcie ładowania danych?
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(snapshot.error.toString()),
                  ); // TODO - jakieś "nie udało się pobrać danych"
                }

                duties = snapshot.data!;

                if (duties.isEmpty) {
                  return Center(
                    child: Text("Brak przydzielonych dyżurów w tym tygodniu"),
                  );
                }

                return ListView(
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
                );
              },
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
        builder: (_) => DutyFormScreen(duty: duty, floor: _floor, weekStart: _weekStart, duties: duties,),
        fullscreenDialog: true,
      ),
    );

    if (saved != true || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          duty == null ? 'Dodano nowy dyżur' : 'Zapisano zmiany',
        ),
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
