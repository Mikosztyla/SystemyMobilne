import "package:bursa_app/models/event.dart";
import "package:bursa_app/screens/admin_panel/events/picker_field.dart";
import "package:bursa_app/utils/date_utils.dart";
import "package:bursa_app/utils/validators.dart";
import "package:bursa_app/theme/event_colors.dart";
import "package:intl/intl.dart";
import "package:material_ui/material_ui.dart";

import 'package:bursa_app/services/event/event_exception.dart';
import 'package:bursa_app/services/event/event_repository.dart';
import 'package:bursa_app/widgets/choice_tile.dart';
import 'package:bursa_app/widgets/labeled_input_field.dart';

class EventFormScreen extends StatefulWidget {
  final Event? event;

  const EventFormScreen({super.key, this.event});

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  bool get _isEditing => widget.event != null;
  late final TextEditingController _titleController;
  late final TextEditingController _placeController;
  late final TextEditingController _organizerController;
  late final TextEditingController _descriptionController;
  late EventType _type;
  late DateTime _date;
  late TimeOfDay _start;
  TimeOfDay? _end;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _endError;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.event?.title);
    _placeController = TextEditingController(text: widget.event?.place);
    _organizerController = TextEditingController(text: widget.event?.organizer);
    _descriptionController = TextEditingController(
      text: widget.event?.description,
    );
    _type = widget.event?.type ?? EventType.meeting;
    final now = DateTime.now();
    _date = widget.event?.start ?? DateTime(now.year, now.month, now.day + 1);
    _start = widget.event == null
        ? const TimeOfDay(hour: 18, minute: 0)
        : TimeOfDay.fromDateTime(widget.event!.start);
    _end = widget.event?.end == null
        ? null
        : TimeOfDay.fromDateTime(widget.event!.end!);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _placeController.dispose();
    _organizerController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final categoryColors = Theme.of(context).extension<EventColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? "Edytuj wydarzenie" : "Nowe wydarzenie"),
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  LabeledInputField(
                    label: "Kategoria",
                    child: GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                        mainAxisExtent: 52,
                      ),
                      children: [
                        for (final type in EventType.values)
                          ChoiceTile(
                            icon: type.icon,
                            label: type.shortLabel,
                            selected: _type == type,
                            colors: categoryColors.forType(type),
                            onTap: () => setState(() => _type = type),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  LabeledInputField(
                    label: "Tytuł",
                    child: TextFormField(
                      keyboardType: TextInputType.text,
                      controller: _titleController,
                      validator: requiredField("tytuł"),
                    ),
                  ),
                  const SizedBox(height: 16),
                  LabeledInputField(
                    label: "Data",
                    child: PickerField(
                      icon: Icons.event_outlined,
                      text: DateFormat(
                        "d MMMM yyyy (EEEE)",
                        "pl",
                      ).format(_date),
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: LabeledInputField(
                          label: "Od",
                          child: PickerField(
                            text: formatTime(_start),
                            onTap: _pickStart,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: LabeledInputField(
                          label: "Do",
                          child: PickerField(
                            text: _end == null ? "opcj." : formatTime(_end!),
                            onTap: _pickEnd,
                            onClear: _end == null
                                ? null
                                : () => setState(() => _end = null),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_endError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _endError!,
                      style: TextStyle(color: colorScheme.error, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 16),
                  LabeledInputField(
                    label: "Miejsce",
                    child: TextFormField(
                      keyboardType: TextInputType.text,
                      controller: _placeController,
                      validator: requiredField("miejsce"),
                    ),
                  ),
                  const SizedBox(height: 16),
                  LabeledInputField(
                    label: "Organizator (opcjonalnie)",
                    child: TextFormField(
                      keyboardType: TextInputType.text,
                      controller: _organizerController,
                    ),
                  ),
                  const SizedBox(height: 16),
                  LabeledInputField(
                    label: "Opis (opcjonalnie)",
                    child: TextFormField(
                      keyboardType: TextInputType.text,
                      controller: _descriptionController,
                      minLines: 3,
                      maxLines: null,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
              child: Column(
                children: [
                  FilledButton(
                    onPressed: _isSaving ? null : _save,
                    child: _isSaving
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              ),
                              SizedBox(width: 12),
                              Text("Zapisuję"),
                            ],
                          )
                        : Text(
                            _isEditing ? "Zapisz zmiany" : "Dodaj wydarzenie",
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickStart() async {
    final picked = await showTimePicker(context: context, initialTime: _start);
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _pickEnd() async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          _end ??
          TimeOfDay(hour: (_start.hour + 1) % 24, minute: _start.minute),
    );
    if (picked != null) setState(() => _end = picked);
  }

  Future<void> _save() async {
    final validateForm = _formKey.currentState!.validate();
    final endValidMessage = validateEnd(_start, _end);
    setState(() {
      _endError = endValidMessage;
    });

    if (endValidMessage != null || !validateForm) {
      return;
    }

    setState(() => _isSaving = true);

    final organizer = _organizerController.text.trim();
    final event = Event(
      id: widget.event?.id ?? '',
      title: _titleController.text.trim(),
      type: _type,
      place: _placeController.text.trim(),
      organizer: organizer.isEmpty ? null : organizer,
      description: _descriptionController.text.trim(),
      start: combineDate(_date, _start),
      end: _end == null ? null : combineDate(_date, _end!),
    );

    try {
      final repository = EventRepository();
      if (_isEditing) {
        await repository.updateEvent(event);
      } else {
        await repository.addEvent(event);
      }

      if (!mounted) return;
      Navigator.pop(context, event);
    } on EventException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
