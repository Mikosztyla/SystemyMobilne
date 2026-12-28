import 'package:bursa_app/models/app_user.dart';
import 'package:bursa_app/screens/admin_panel/residents/confirm_email_alert.dart';
import 'package:bursa_app/utils/validators.dart';
import 'package:bursa_app/services/resident/resident_repository.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/constants.dart';
import 'package:bursa_app/services/auth/auth_service.dart';
import 'package:bursa_app/services/resident/resident_exception.dart';
import 'package:bursa_app/theme/admin_colors.dart';
import 'package:bursa_app/theme/color_pair.dart';
import 'package:bursa_app/widgets/choice_tile.dart';
import 'package:bursa_app/widgets/labeled_input_field.dart';

class ResidentFormScreen extends StatefulWidget {
  final AppUser? user;

  const ResidentFormScreen({super.key, this.user});

  @override
  State<ResidentFormScreen> createState() => _ResidentFormScreenState();
}

class _ResidentFormScreenState extends State<ResidentFormScreen> {
  bool get _isEditing => widget.user != null;
  late final TextEditingController _emailController;
  late final TextEditingController _nameController;
  late final TextEditingController _surnameController;
  late int _floor;
  late int? _room;
  late UserRole _role;
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.user?.email);
    _nameController = TextEditingController(text: widget.user?.name);
    _surnameController = TextEditingController(text: widget.user?.surname);
    _floor = widget.user?.floor ?? 3;
    _role = widget.user?.role ?? UserRole.resident;
    _room = widget.user?.roomNumber;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _surnameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = _auth.currentUid;
    final colorScheme = Theme.of(context).colorScheme;
    final adminColors = Theme.of(context).extension<AdminColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? "Edytuj mieszkankę" : "Nowa mieszkanka"),
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: LabeledInputField(
                          label: "Imię",
                          child: TextFormField(
                            keyboardType: TextInputType.text,
                            controller: _nameController,
                            validator: requiredField("imię"),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LabeledInputField(
                          label: "Nazwisko",
                          child: TextFormField(
                            keyboardType: TextInputType.text,
                            controller: _surnameController,
                            validator: requiredField("nazwisko"),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LabeledInputField(
                    label: "E-mail",
                    child: TextFormField(
                      keyboardType: TextInputType.emailAddress,
                      controller: _emailController,
                      validator: validateEmail,
                      enabled: !_isEditing,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: LabeledInputField(
                          label: "Piętro",
                          child: SegmentedButton<int>(
                            segments: const [
                              ButtonSegment(value: 1, label: Text("I")),
                              ButtonSegment(value: 2, label: Text("II")),
                              ButtonSegment(value: 3, label: Text("III")),
                              ButtonSegment(value: 4, label: Text("IV")),
                            ],
                            selected: {_floor},
                            onSelectionChanged: (Set<int> selection) {
                              setState(() {
                                _floor = selection.first;
                                _room = null;
                              });
                            },
                            showSelectedIcon: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: LabeledInputField(
                          label: "Pokój",
                          child: DropdownButtonFormField<int>(
                            initialValue: _room,
                            key: ValueKey(_floor),
                            menuMaxHeight: 320,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                            ),
                            items: [
                              for (final room in roomsOnFloor(_floor))
                                DropdownMenuItem(
                                  value: room,
                                  child: Text("$room"),
                                ),
                            ],
                            onChanged: (room) => setState(() => _room = room),
                            validator: (room) =>
                                room == null ? "Wybierz" : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (uid != widget.user?.id) ...[
                    const SizedBox(height: 16),
                    LabeledInputField(
                      label: "Rola",
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: IntrinsicWidth(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ChoiceTile(
                                icon: Icons.person_outline_rounded,
                                label: "Mieszkanka",
                                selected: _role == UserRole.resident,
                                colors: adminColors.residents,
                                onTap: () => _onRoleChanged(UserRole.resident),
                              ),
                              const SizedBox(height: 12),
                              ChoiceTile(
                                icon: Icons.admin_panel_settings_outlined,
                                label: "Administrator",
                                selected: _role == UserRole.admin,
                                colors: ColorPair(
                                  background: colorScheme.primaryContainer,
                                  foreground: colorScheme.onPrimaryContainer,
                                ),
                                onTap: () => _onRoleChanged(UserRole.admin),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
              child: Column(
                children: [
                  if (!_isEditing) ...[
                    const SizedBox(height: 16),
                    const Text(
                      "Na podany e-mail zostanie wysłane zaproszenie z linkiem do ustawienia hasła.",
                      textAlign: TextAlign.center,
                    ),
                  ],

                  const SizedBox(height: 16),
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
                            _isEditing ? "Zapisz zmiany" : "Dodaj mieszkankę",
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

  Future<void> _onRoleChanged(UserRole? newRole) async {
    if (newRole == null || newRole == _role) return;

    final colorScheme = Theme.of(context).colorScheme;

    if (newRole == UserRole.admin) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.admin_panel_settings_outlined, size: 32),
          title: const Text("Nadać uprawnienia administratora?"),
          content: const Text(
            "Ta osoba będzie mogła zarządzać mieszkańcami, wydarzeniami, dyżurami i\u00A0pralnią.",
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Anuluj"),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                minimumSize: const Size(64, 40),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text("Nadaj uprawnienia"),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      if (!mounted) return;
    }

    setState(() => _role = newRole);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    if (!_isEditing && !await ConfirmEmailDialog.show(context, email)) return;
    if (!mounted) return;

    setState(() => _isSaving = true);

    final user = AppUser(
      id: widget.user?.id ?? '',
      name: _nameController.text.trim(),
      surname: _surnameController.text.trim(),
      email: email,
      floor: _floor,
      roomNumber: _room!,
      role: _role,
      notifyDuties: widget.user?.notifyDuties ?? true,
      notifyLaundry: widget.user?.notifyLaundry ?? true,
    );

    try {
      final repository = ResidentRepository();
      if (_isEditing) {
        await repository.updateResident(user);
      } else {
        await repository.addResident(user);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } on ResidentException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
