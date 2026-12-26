import "package:bursa_app/constants.dart";
import "package:bursa_app/models/duty.dart";
import "package:bursa_app/screens/utils/room_utils.dart";
import "package:bursa_app/theme/duty_colors.dart";
import "package:material_ui/material_ui.dart";

import "../../../services/duty/duty_exception.dart";
import "../../../services/duty/duty_repository.dart";
import "../../../widgets/labeled_input_field.dart";
import "duty_context_header.dart";

class DutyFormScreen extends StatefulWidget {
  final Duty? duty;
  final int floor;
  final DateTime weekStart;
  final duties;

  const DutyFormScreen({
    super.key,
    this.duty,
    required this.floor,
    required this.weekStart,
    required this.duties,
  });

  @override
  State<DutyFormScreen> createState() => _DutyFormScreenState();
}

class _DutyFormScreenState extends State<DutyFormScreen> {
  bool get _isEditing => widget.duty != null;

  late DutyType? _type = widget.duty?.type;
  late final DateTime _start = widget.weekStart;
  late final int _floor = widget.floor;
  late List<int> _roomsAssigned = widget.duty?.roomNumbers ?? [];
  late final List<int> _rooms = roomsOnFloor(_floor);
  late final Map<DutyType, Duty> _taken = {
    for (final Duty d in widget.duties)
      if (d.id != widget.duty?.id) d.type: d,
  };
  bool _isSaving = false;
  String? _typeError;
  String? _roomsError;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme
        .of(context)
        .textTheme;
    final colorScheme = Theme
        .of(context)
        .colorScheme;
    final dutyColors = Theme.of(context).extension<DutyColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? "Edytuj przydział" : "Nowy przydział"),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          DutyContextHeader(weekStart: _start, floor: _floor),
          LabeledInputField(
            label: "Dyżur",
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in DutyType.values)
                  if(!_isEditing || type == _type) ...[
                    ChoiceChip(
                      avatar: Icon(type.icon, size: 18),
                      label: Text(
                        _taken[type] == null
                            ? type.label
                            : '${type.label} · ${formatRooms(
                            _taken[type]!.roomNumbers, short: true)}',
                      ),
                      selected: _type == type,
                      onSelected: _isEditing
                          ? (_) {}
                          : _taken[type] != null
                          ? null
                          : (_) =>
                          setState(() {
                            _type = type;
                            _typeError = null;
                          }),
                      showCheckmark: false,
                      selectedColor: dutyColors
                          .forType(type)
                          .background,
                    ),
                  ]
              ],
            ),
          ),
          SizedBox(height: 12,),
          LabeledInputField(
            label: 'Pokoje',
            child: GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                mainAxisExtent: 52,
              ),
              children: [
                for (final room in _rooms)
                  _RoomTile(
                    room: room,
                    selected: _roomsAssigned.contains(room),
                    onTap: () =>
                        setState(() {
                          if (!_roomsAssigned.remove(room)) {
                            _roomsAssigned.add(room);
                          }
                          _roomsError = null;
                        }),
                  ),
              ],
            ),
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final error in [_typeError, _roomsError])
                if (error != null) ...[
                  Row(
                    children: [
                      Icon(Icons.error_outline_rounded, size: 18,
                          color: colorScheme.error),
                      const SizedBox(width: 6),
                      Expanded(child: Text(
                          error, style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.error,))),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text("Zapisuję"),
                  ],
                )
                    : Text(_isEditing ? "Zapisz zmiany" : "Dodaj dyżur"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() {
      _typeError = _type == null ? 'Wybierz dyżur' : null;
      _roomsError = _roomsAssigned.isEmpty
          ? 'Wybierz co najmniej jeden pokój'
          : null;
    });
    if (_typeError != null || _roomsError != null) return;

    setState(() => _isSaving = true);

    final duty = Duty(
      id: widget.duty?.id ?? '',
      start: _start,
      floor: _floor,
      type: _type!,
      roomNumbers: _roomsAssigned.toList()
        ..sort(),
    );

    try {
      final repository = DutyRepository();
      if (_isEditing) {
        await repository.updateDuty(duty);
        if (!mounted) return;
        Navigator.pop(context, true);
        return;
      }

      await repository.assignDuty(duty);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Dodano: ${_type!.label} · ${formatRooms(duty.roomNumbers)}"),
        ),
      );

      setState(() {
        _taken[_type!] = duty;
        _type = null;
        _roomsAssigned.clear();
      });
    } on DutyTakenException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_type!.label} jest już przypisana: ${formatRooms(
                e.existing.roomNumbers)}',
          ),
        ),
      );
      setState(() {
        _taken[e.existing.type] = e.existing;
        _type = null;
      });
    } on DutyException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _RoomTile extends StatelessWidget {
  final int room;
  final bool selected;
  final VoidCallback onTap;

  const _RoomTile({
    required this.room,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;
    final textTheme = Theme
        .of(context)
        .textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Pokój $room',
      excludeSemantics: true,
      child: Material(
        color: selected
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: selected ? colorScheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              '$room',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: selected
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
