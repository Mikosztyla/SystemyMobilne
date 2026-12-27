import 'dart:async';

import 'package:bursa_app/screens/admin_panel/events/event_tile_admin.dart';
import 'package:bursa_app/screens/events/day_header.dart';
import 'package:bursa_app/screens/utils/date_utils.dart';
import 'package:bursa_app/services/connectivity_service.dart';
import 'package:bursa_app/widgets/loading_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../../constants.dart';
import '../../../models/event.dart';
import '../../../models/live_list.dart';
import '../../../services/event/event_exception.dart';
import '../../../services/event/event_repository.dart';
import '../../../widgets/error_view.dart';
import '../../../widgets/info_view.dart';
import '../../../widgets/offline_banner.dart';
import 'event_form_screen.dart';

const pageSize = 20;

class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventScreenState();
}

class _AdminEventScreenState extends State<AdminEventsScreen> {
  final _repository = EventRepository();
  bool _past = false;
  int _currentLimit = pageSize;
  late Stream<LiveList<Event>> _eventStream = _loadEvents();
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
      appBar: AppBar(title: const Text("Zarządzaj wydarzeniami")),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(null),
        icon: Icon(Icons.add_outlined, size: 28),
        label: Text(
          "Dodaj wydarzenie",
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
          Padding(
            padding: EdgeInsetsGeometry.symmetric(vertical: 8, horizontal: 16),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.event_available_outlined),
                  label: Text(
                    "Minione",
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.event_outlined),
                  label: Text(
                    "Nadchodzące",
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
              selected: {_past},
              onSelectionChanged: (selection) {
                setState(() {
                  _past = selection.first;
                  _currentLimit = pageSize;
                  _eventStream = _loadEvents();
                });
              },
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: ConnectivityService.instance,
              builder: (context, _) => StreamBuilder<LiveList<Event>>(
                key: ValueKey(_past),
                stream: _eventStream,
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
                  final offline = ConnectivityService.instance.isOffline;

                  if (data.items.isEmpty) {
                    if (offline) {
                      return const ErrorView(
                        title: "Jesteś offline",
                        message: "Połącz się z internetem, żeby zobaczyć wydarzenia.",
                        bottomSpace: fabBottomSpace,
                      );
                    }
                    if (data.fromCache) {
                      return LoadingView(bottomSpace: fabBottomSpace);
                    }
                    return InfoView(
                      icon: _past
                          ? Icons.history
                          : Icons.event_available_outlined,
                      title: _past
                          ? 'Brak minionych wydarzeń'
                          : 'Brak nadchodzących wydarzeń',
                      message: _past
                          ? 'Zakończone wydarzenia pojawią się tutaj.'
                          : 'Dodaj wydarzenie, aby mieszkanki mogły je zobaczyć.',
                      bottomSpace: fabBottomSpace,
                    );
                  }

                  final events = data.items;

                  return Column(
                    children: [
                      if (offline) OfflineBanner(),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(16, 16, 16, 124),
                          children: [
                            for (var i = 0; i < events.length; i++) ...[
                              if (i == 0 ||
                                  startOfDay(events[i].start) !=
                                      startOfDay(events[i - 1].start)) ...[
                                if (i != 0) SizedBox(height: 8),
                                DayHeader(
                                  date: events[i].start,
                                  showYear: true,
                                ),
                                SizedBox(height: 8),
                              ],
                              EventTileAdmin(
                                event: events[i],
                                onDelete: () => _deleteEvent(events[i]),
                                onEdit: () => _openForm(events[i]),
                              ),
                              SizedBox(height: 4),
                            ],
                            if (_past && events.length == _currentLimit)
                              Center(
                                child: TextButton.icon(
                                  onPressed: () => setState(() {
                                    _currentLimit += pageSize;
                                    _eventStream = _loadEvents();
                                  }),
                                  style: TextButton.styleFrom(
                                    textStyle: const TextStyle(fontSize: 18),
                                  ),
                                  icon: Icon(
                                    Icons.expand_more_rounded,
                                    size: 24,
                                  ),
                                  label: Text("Pokaż starsze"),
                                ),
                              ),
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

  Stream<LiveList<Event>> _loadEvents() {
    return _past
        ? _repository.watchPast(_currentLimit)
        : _repository.watchUpcoming();
  }

  Future<void> _openForm(Event? event) async {
    final saved = await Navigator.push<Event>(
      context,
      MaterialPageRoute(
        builder: (_) => EventFormScreen(event: event),
        fullscreenDialog: true,
      ),
    );

    if (saved == null || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          event == null ? 'Dodano nowe wydarzenie' : 'Zapisano zmiany',
        ),
      ),
    );

    final isUpcoming = !saved.start.isBefore(startOfDay(DateTime.now()));
    if (isUpcoming == _past) {
      setState(() {
        _past = !isUpcoming;
        _currentLimit = pageSize;
        _eventStream = _loadEvents();
      });
    }
  }

  Future<void> _deleteEvent(Event event) async {
    final colorScheme = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.highlight_remove_outlined,
          color: colorScheme.error,
          size: 32,
        ),
        title: Text('Usunąć: ${event.title}?'),
        content: Text(
          "Wydarzenie zostanie usunięte",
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
      await _repository.deleteEvent(event);
    } on EventException catch (e) {
      errorMessage = e.message;
    }

    if (!mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Usunięto wydarzenie ${event.title}")),
      );
    }
  }
}
