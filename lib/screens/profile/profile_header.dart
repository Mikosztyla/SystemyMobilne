import 'package:bursa_app/models/app_user.dart';
import 'package:bursa_app/widgets/admin_badge.dart';
import 'package:bursa_app/widgets/user_avatar.dart';
import 'package:material_ui/material_ui.dart';

class ProfileHeader extends StatelessWidget{
  final AppUser user;

  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        UserAvatar(initials: user.initials, size: 36),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${user.name} ${user.surname}",
                style: textTheme.bodyLarge?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (user.isAdmin) ...[
                const SizedBox(height: 4),
                const AdminBadge(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}