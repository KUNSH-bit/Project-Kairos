import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import 'profile_avatar_button.dart';

class ProfileTabView extends StatelessWidget {
  final UserProfile profile;
  final ThemeMode themeMode;
  final ValueChanged<bool> onToggleDarkMode;
  final VoidCallback onOpenVirtualId;
  final VoidCallback onOpenSettings;

  const ProfileTabView({
    super.key,
    required this.profile,
    required this.themeMode,
    required this.onToggleDarkMode,
    required this.onOpenVirtualId,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ProfileAvatar(
                  name: profile.fullName,
                  avatarPath: profile.avatarPath,
                  radius: 34,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.fullName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        '${profile.rollOrFacultyId} • ${profile.department}',
                      ),
                      Text('Age ${profile.age} • ${profile.gender}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
            title: const Text('Dark Mode'),
            subtitle: const Text('Switch between light and dark theme'),
            value: isDark,
            onChanged: onToggleDarkMode,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.credit_card),
                title: const Text('Virtual College ID'),
                subtitle: const Text('Open digital ID card'),
                trailing: const Icon(Icons.chevron_right),
                onTap: onOpenVirtualId,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('All Settings'),
                subtitle: const Text('Change PFP, reminder timing & account'),
                trailing: const Icon(Icons.chevron_right),
                onTap: onOpenSettings,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
