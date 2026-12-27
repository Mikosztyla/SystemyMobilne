import 'package:bursa_app/models/app_user.dart';
import 'package:bursa_app/widgets/admin_badge.dart';
import 'package:bursa_app/widgets/user_avatar.dart';
import 'package:material_ui/material_ui.dart';

import 'package:bursa_app/services/auth/auth_service.dart';

class ResidentTile extends StatelessWidget {
  final AppUser user;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const ResidentTile({
    super.key,
    required this.user,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final uid = AuthService().currentUid;

    return ListTile(
      tileColor: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: uid == user.id
          ? UserAvatar(initials: user.initials, size: 20)
          : UserAvatar(
              initials: user.initials,
              size: 20,
              backgroundColor: colorScheme.secondaryContainer,
              textColor: colorScheme.onSecondaryContainer,
            ),
      title: Text(
        "${user.name} ${user.surname}",
        style: textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: colorScheme.onSurface,
        ),
      ),
      subtitle: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            "pokój ${user.roomNumber}",
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (user.isAdmin) const AdminBadge(),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            color: colorScheme.primary,
            iconSize: 24,
            tooltip: "Edytuj",
          ),
          Visibility(
            visible: uid != user.id,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.person_remove_alt_1_outlined),
              color: colorScheme.error,
              iconSize: 24,
              tooltip: "Usuń",
            ),
          ),
        ],
      ),
    );
  }
}
