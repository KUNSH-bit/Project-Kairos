import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../models/user_role.dart';
import '../widgets/account_sidebar_drawer.dart';
import '../widgets/profile_avatar_button.dart';

class AdminConsoleScreen extends StatefulWidget {
  final UserProfile adminProfile;
  final List<UserProfile> users;
  final ValueChanged<UserProfile> onImpersonateUser;
  final VoidCallback onOpenVirtualId;
  final VoidCallback onOpenSettings;

  const AdminConsoleScreen({
    super.key,
    required this.adminProfile,
    required this.users,
    required this.onImpersonateUser,
    required this.onOpenVirtualId,
    required this.onOpenSettings,
  });

  @override
  State<AdminConsoleScreen> createState() => _AdminConsoleScreenState();
}

class _AdminConsoleScreenState extends State<AdminConsoleScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final matches = widget.users.where((u) {
      if (u.role == UserRole.admin) return false;
      if (q.isEmpty) return true;
      return u.fullName.toLowerCase().contains(q) ||
          u.rollOrFacultyId.toLowerCase().contains(q) ||
          u.role.name.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('Admin Console'),
        actions: [
          ProfileAvatar(
            name: widget.adminProfile.fullName,
            avatarPath: widget.adminProfile.avatarPath,
            radius: 18,
            onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      endDrawer: AccountSidebarDrawer(
        profile: widget.adminProfile,
        onOpenVirtualId: widget.onOpenVirtualId,
        onOpenSettings: widget.onOpenSettings,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search student or professor by name, ID, or role',
                prefixIcon: Icon(Icons.manage_search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final user = matches[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: ProfileAvatar(
                      name: user.fullName,
                      avatarPath: user.avatarPath,
                      radius: 20,
                    ),
                    title: Text(user.fullName),
                    subtitle: Text(
                      '${user.rollOrFacultyId} • ${user.role.name}',
                    ),
                    trailing: FilledButton.tonal(
                      onPressed: () => widget.onImpersonateUser(user),
                      child: const Text('Act As'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
