import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../widgets/profile_avatar_button.dart';

class SettingsScreen extends StatelessWidget {
  final UserProfile profile;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final int reminderLeadMinutes;
  final ValueChanged<int> onReminderLeadChanged;
  final ValueChanged<String?> onAvatarChanged;
  final VoidCallback onSignOut;

  const SettingsScreen({
    super.key,
    required this.profile,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.reminderLeadMinutes,
    required this.onReminderLeadChanged,
    required this.onAvatarChanged,
    required this.onSignOut,
  });

  Future<void> _promptAvatarChange(BuildContext context) async {
    final controller = TextEditingController(text: profile.avatarPath ?? '');
    final picked = await showDialog<String?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Profile Picture'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Image file path (leave empty to reset)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: const Text('Reset'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (picked != null) {
      onAvatarChanged(picked.isEmpty ? null : picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ProfileAvatar(
                name: profile.fullName,
                avatarPath: profile.avatarPath,
                radius: 54,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _promptAvatarChange(context),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Change Profile Picture'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.light,
                label: Text('Light'),
                icon: Icon(Icons.light_mode_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text('Dark'),
                icon: Icon(Icons.dark_mode_outlined),
              ),
              ButtonSegment(
                value: ThemeMode.system,
                label: Text('System'),
                icon: Icon(Icons.settings_brightness_outlined),
              ),
            ],
            selected: {themeMode},
            onSelectionChanged: (set) => onThemeModeChanged(set.first),
          ),
          const SizedBox(height: 24),
          Text(
            'Class Reminders',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: reminderLeadMinutes,
            decoration: const InputDecoration(
              labelText: 'Notify before class starts',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: 5, child: Text('5 minutes before')),
              DropdownMenuItem(value: 10, child: Text('10 minutes before')),
              DropdownMenuItem(
                value: 15,
                child: Text('15 minutes before (Default)'),
              ),
              DropdownMenuItem(value: 30, child: Text('30 minutes before')),
            ],
            onChanged: (val) {
              if (val != null) onReminderLeadChanged(val);
            },
          ),
          const SizedBox(height: 32),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.switch_account_outlined),
            title: const Text('Switch Account / Sign Out'),
            onTap: () {
              Navigator.pop(context);
              onSignOut();
            },
          ),
        ],
      ),
    );
  }
}
