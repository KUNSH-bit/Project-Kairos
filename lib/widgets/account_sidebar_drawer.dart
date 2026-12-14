import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import 'profile_avatar_button.dart';

class AccountSidebarDrawer extends StatelessWidget {
  final UserProfile profile;
  final VoidCallback onOpenVirtualId;
  final VoidCallback onOpenSettings;

  const AccountSidebarDrawer({
    super.key,
    required this.profile,
    required this.onOpenVirtualId,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  ProfileAvatar(
                    name: profile.fullName,
                    avatarPath: profile.avatarPath,
                    radius: 30,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.fullName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          profile.role.name.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: const Text('Roll / Faculty ID'),
              subtitle: Text(profile.rollOrFacultyId),
            ),
            ListTile(
              leading: const Icon(Icons.cake_outlined),
              title: const Text('Age'),
              subtitle: Text('${profile.age} years'),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Gender'),
              subtitle: Text(profile.gender),
            ),
            ListTile(
              leading: const Icon(Icons.apartment_outlined),
              title: const Text('Department'),
              subtitle: Text(profile.department),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.pop(context);
                  onOpenVirtualId();
                },
                icon: const Icon(Icons.credit_card),
                label: const Text('Virtual College ID'),
              ),
            ),
            const Spacer(),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: const Icon(Icons.settings),
                title: const Text('Settings'),
                subtitle: const Text('Theme, PFP, reminders & account'),
                onTap: () {
                  Navigator.pop(context);
                  onOpenSettings();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
