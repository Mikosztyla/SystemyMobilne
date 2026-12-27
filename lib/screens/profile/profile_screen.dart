import 'package:bursa_app/models/app_user.dart';
import 'package:bursa_app/screens/login_screen.dart';
import 'package:bursa_app/screens/profile/admin_panel_button.dart';
import 'package:bursa_app/screens/profile/profile_header.dart';
import 'package:bursa_app/screens/profile/settings_group.dart';
import 'package:bursa_app/screens/profile/switch_tile.dart';
import 'package:bursa_app/services/auth/auth_service.dart';
import 'package:bursa_app/services/resident/resident_exception.dart';
import 'package:bursa_app/services/resident/resident_repository.dart';
import 'package:bursa_app/widgets/loading_view.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/widgets/error_view.dart';
import 'package:bursa_app/screens/profile/constants.dart';
import 'package:bursa_app/screens/profile/info_tile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Map<String, bool> _notifications = {};
  late final Future<AppUser> _userFuture;
  final _repository = ResidentRepository();
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();
    _userFuture = _loadUser();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Profil")),
      body: FutureBuilder(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error);
          }

          final user = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              ProfileHeader(user: user),
              const SizedBox(height: 16),
              SettingsGroup(
                children: [
                  InfoTile(
                    icon: Icons.bed_rounded,
                    label: "Pokój",
                    value: "${user.roomNumber} · ${user.floorLabel}",
                  ),
                  InfoTile(
                    icon: Icons.mail_outline_rounded,
                    label: "E-mail",
                    value: user.email,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (user.isAdmin) const AdminPanelButton(),
              const SizedBox(height: 16),
              Text(
                "POWIADOMIENIA I WYGLĄD",
                style: textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              SettingsGroup(
                children: [
                  SwitchTile(
                    icon: Icons.cleaning_services_outlined,
                    title: "Przypomnienia o dyżurach",
                    subtitle: "Twój dyżur na ten tydzień",
                    value: _notifications[UserFields.notifyDuties]!,
                    onChanged: (bool value) {
                      _onSwitchChanged(value, UserFields.notifyDuties);
                    },
                  ),
                  SwitchTile(
                    icon: Icons.local_laundry_service_outlined,
                    title: "Koniec prania",
                    subtitle: "Gdy minie czas programu",
                    value: _notifications[UserFields.notifyLaundry]!,
                    onChanged: (bool value) {
                      setState(() {
                        _onSwitchChanged(value, UserFields.notifyLaundry);
                      });
                    },
                  ),
                  // uncommend when dark theme is added
                  // ListTile(
                  //   leading: Icon(Icons.dark_mode_outlined, size: iconSize),
                  //   subtitle: Text(
                  //     "Zgodny z systemem",
                  //     style: textTheme.bodyMedium?.copyWith(
                  //       color: colorScheme.onSurfaceVariant,
                  //     ),
                  //   ),
                  //   title: Text(
                  //     "Motyw",
                  //     style: textTheme.bodyLarge?.copyWith(
                  //       fontWeight: FontWeight.w700,
                  //       color: colorScheme.onSurface,
                  //     ),
                  //   ),
                  //   trailing: Icon(Icons.chevron_right_rounded, size: iconSize),
                  //   onTap: () {}, //TODO
                  // ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_outlined, size: iconSize),
                label: Text(
                  "Wyloguj się",
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.error,
                    fontSize: 16,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  side: BorderSide(color: colorScheme.outlineVariant),
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<AppUser> _loadUser() async {
    final uid = _auth.currentUid!;
    final user = await _repository.getUser(uid);

    _notifications[UserFields.notifyDuties] = user.notifyDuties;
    _notifications[UserFields.notifyLaundry] = user.notifyLaundry;

    return user;
  }

  Future<void> _onSwitchChanged(bool value, String name) async {
    setState(() {
      _notifications[name] = value;
    });

    try {
      final uid = _auth.currentUid!;
      await _repository.updateNotification(uid, name, value);
    } on ResidentException catch (e) {
      if (!mounted) return;
      setState(() {
        _notifications[name] = !value;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }
}
