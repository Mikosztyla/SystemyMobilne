import 'package:bursa_app/models/machine.dart';
import 'package:bursa_app/screens/utils/validators.dart';
import 'package:bursa_app/services/laundry/laundry_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../../services/laundry/laundry_exception.dart';
import '../../../theme/color_pair.dart';
import '../../../widgets/choice_tile.dart';
import '../../../widgets/labeled_input_field.dart';
import '../../laundry/machine_status_colors.dart';

class MachineFormScreen extends StatefulWidget {
  final Machine? machine;

  const MachineFormScreen({super.key, this.machine});

  @override
  State<MachineFormScreen> createState() => _MachineFormScreenState();
}

class _MachineFormScreenState extends State<MachineFormScreen> {
  bool get _isEditing => widget.machine != null;
  late final TextEditingController _nameController;
  late final TextEditingController _placeController;
  late final TextEditingController _qrCodeController;
  late final TextEditingController _priceController;
  late bool _outOfOrder;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.machine?.name);
    _placeController = TextEditingController(text: widget.machine?.place);
    _qrCodeController = TextEditingController(text: widget.machine?.qrCode);
    final price = widget.machine?.priceGrosze;
    _priceController = TextEditingController(
      text: price == null
          ? ''
          : (price / 100).toStringAsFixed(2).replaceAll('.', ','),
    );
    _outOfOrder = widget.machine?.outOfOrder ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _placeController.dispose();
    _qrCodeController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (freeBg, freeFg) = MachineStatus.free.colors(context);
    final (brokenBg, brokenFg) = MachineStatus.outOfOrder.colors(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? "Edytuj urządzenie" : "Nowe urządzenie"),
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 24),
                children: [
                  SizedBox(height: 16),
                  LabeledInputField(
                    label: "Nazwa",
                    child: TextFormField(
                      keyboardType: TextInputType.text,
                      controller: _nameController,
                      validator: requiredField("nazwę"),
                    ),
                  ),
                  SizedBox(height: 16),
                  LabeledInputField(
                    label: "Miejsce",
                    child: TextFormField(
                      keyboardType: TextInputType.text,
                      controller: _placeController,
                      validator: requiredField("miejsce"),
                    ),
                  ),
                  SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: LabeledInputField(
                          label: "Kod QR",
                          child: TextFormField(
                            keyboardType: TextInputType.text,
                            controller: _qrCodeController,
                            validator: requiredField("kod QR"),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: LabeledInputField(
                          label: "Cena za pranie",
                          child: TextFormField(
                            keyboardType: TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            controller: _priceController,
                            validator: validatePrice,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  LabeledInputField(
                    label: 'Stan',
                    child: Row(
                      children: [
                        Expanded(
                          child: ChoiceTile(
                            icon: Icons.check_circle_outline_rounded,
                            label: 'Sprawna',
                            selected: !_outOfOrder,
                            colors: ColorPair(
                              background: freeBg,
                              foreground: freeFg,
                            ),
                            onTap: () => setState(() => _outOfOrder = false),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ChoiceTile(
                            icon: Icons.build_outlined,
                            label: 'Awaria',
                            selected: _outOfOrder,
                            colors: ColorPair(
                              background: brokenBg,
                              foreground: brokenFg,
                            ),
                            onTap: () => setState(() => _outOfOrder = true),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24, horizontal: 24),
              child: Column(
                children: [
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
                        : Text(
                            _isEditing ? "Zapisz zmiany" : "Dodaj urządzenie",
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final machine = Machine(
      id: widget.machine?.id ?? '',
      name: _nameController.text.trim(),
      place: _placeController.text.trim(),
      qrCode: _qrCodeController.text.trim(),
      priceGrosze:
          (double.parse(_priceController.text.trim().replaceAll(',', '.')) *
                  100)
              .round(),
      outOfOrder: _outOfOrder,
    );

    try {
      final repository = LaundryRepository();
      if (_isEditing) {
        await repository.updateMachine(machine);
      } else {
        await repository.addMachine(machine);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } on LaundryException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
