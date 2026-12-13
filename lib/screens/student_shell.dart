import 'package:material_ui/material_ui.dart';

import '../models/announcement.dart';
import '../models/assignment.dart';
import '../models/subject_attendance.dart';
import '../models/timetable_slot.dart';

class StudentShell extends StatefulWidget {
  final String userIdentifier;
  final int reminderLeadMinutes;
  final ValueChanged<int> onReminderLeadChanged;
  final List<TimetableSlot> slots;
  final List<SubjectAttendance> attendance;
  final List<Assignment> assignments;
  final ValueChanged<String> onToggleAssignmentDone;
  final List<Announcement> announcements;
  final VoidCallback onLogout;

  const StudentShell({
    super.key,
    required this.userIdentifier,
    required this.reminderLeadMinutes,
    required this.onReminderLeadChanged,
    required this.slots,
    required this.attendance,
    required this.assignments,
    required this.onToggleAssignmentDone,
    required this.announcements,
    required this.onLogout,
  });

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _selectedIndex = 0;

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildTimetableTab(context),
      _buildAttendanceTab(context),
      _buildAssignmentsTab(context),
      _buildAnnouncementsTab(context),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Portal'),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'Reminder Lead Time',
            initialValue: widget.reminderLeadMinutes,
            onSelected: widget.onReminderLeadChanged,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 10, child: Text('Remind 10 min before')),
              PopupMenuItem(
                value: 15,
                child: Text('Remind 15 min before (Default)'),
              ),
              PopupMenuItem(value: 30, child: Text('Remind 30 min before')),
            ],
            icon: const Icon(Icons.notifications_active_outlined),
          ),
          IconButton(
            tooltip: 'Switch Role / Logout',
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule),
            label: 'Timetable',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'Attendance',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Assignments',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: 'Notices',
          ),
        ],
      ),
    );
  }

  Widget _buildTimetableTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Signed in as ${widget.userIdentifier} • Alert ${widget.reminderLeadMinutes}m prior',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        for (final slot in widget.slots)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(slot.subjectName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    '${_formatTime(slot.startTime)} – ${_formatTime(slot.endTime)} • ${slot.room}',
                  ),
                  Text('Faculty: ${slot.professorName}'),
                  if (slot.changeNote != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${slot.status.name.toUpperCase()}: ${slot.changeNote}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAttendanceTab(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.attendance.length,
      itemBuilder: (context, index) {
        final item = widget.attendance[index];
        final pct = item.percentage.toStringAsFixed(1);
        final safeBunks = item.maxBunksAllowed(minPercentage: 75.0);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.courseCode} • ${item.subjectName}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (item.percentage / 100.0).clamp(0.0, 1.0),
                ),
                const SizedBox(height: 8),
                Text(
                  '$pct% (${item.attendedClasses}/${item.totalClasses} classes) • '
                  'Safe bunks at 75%: $safeBunks',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAssignmentsTab(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.assignments.length,
      itemBuilder: (context, index) {
        final asg = widget.assignments[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: CheckboxListTile(
            value: asg.isCompletedLocally,
            onChanged: (_) => widget.onToggleAssignmentDone(asg.id),
            title: Text(asg.title),
            subtitle: Text(
              '${asg.subjectName} • Due ${_formatTime(asg.dueDate)} '
              '(${asg.dueDate.day}/${asg.dueDate.month})\n${asg.description}',
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  Widget _buildAnnouncementsTab(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.announcements.length,
      itemBuilder: (context, index) {
        final ann = widget.announcements[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(
              ann.isUrgent ? Icons.priority_high : Icons.info_outline,
            ),
            title: Text(ann.title),
            subtitle: Text(
              '${ann.authorName}${ann.subjectName != null ? ' • ${ann.subjectName}' : ''}\n${ann.body}',
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
