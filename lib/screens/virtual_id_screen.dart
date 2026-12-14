import 'package:material_ui/material_ui.dart';
import '../models/user_profile.dart';
import '../widgets/profile_avatar_button.dart';

class VirtualIdScreen extends StatelessWidget {
  final UserProfile profile;

  const VirtualIdScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Virtual College ID')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'DIGITAL CAMPUS IDENTITY PASS',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          letterSpacing: 1.1,
                          color: scheme.primary,
                        ),
                  ),
                  const SizedBox(height: 18),
                  ProfileAvatar(
                    name: profile.fullName,
                    avatarPath: profile.avatarPath,
                    radius: 46,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    profile.fullName,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ID: ${profile.rollOrFacultyId} • ${profile.role.name.toUpperCase()}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${profile.department} • Age ${profile.age} • ${profile.gender}',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.qr_code_2, size: 42),
                        const SizedBox(width: 12),
                        Text(
                          profile.rollOrFacultyId,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}