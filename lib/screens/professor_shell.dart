import 'package:material_ui/material_ui.dart';

import '../models/announcement.dart';
import '../models/assignment.dart';
import '../models/subject_attendance.dart';
import '../models/timetable_slot.dart';

class ProfessorShell extends StatefulWidget {
  final String userIdentifier;
  final List<TimetableSlot> slots;
  final void Function(String slotId, TimetableStatus status, String? note)
  onUpdateSlotStatus;
  final List<SubjectAttendance> attendance;
  final void Function(String subjectId, bool attended) onRecordClassAttendance;
  final void Function(Announcement announcement) onAddAnnouncement;
  final void Function(Assignment assignment) onAddAssignment;
  final VoidCallback onLogout;

  const ProfessorShell({
    super.key,
    required this.userIdentifier,
    required this.slots,
    required this.onUpdateSlotStatus,
    required this.attendance,
    required this.onRecordClassAttendance,
    required this.onAddAnnouncement,
    required this.onAddAssignment,
    required this.onLogout,
  });

  @override
  State<ProfessorShell> createState() => _ProfessorShellState();
}

class _ProfessorShellState extends State<ProfessorShell> {
  int _selectedIndex = 0;
  final _noticeTitleController = TextEditingController();
  final _noticeBodyController = TextEditingController();
  bool _noticeUrgent = false;

  @override
  void dispose() {
    _noticeTitleController.dispose();
    _noticeBodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildClassesTab(context),
      _buildAttendanceTab(context),
      _buildPostNoticeTab(context),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Professor Portal'),
        actions: [
          IconButton(
            tooltip: 'Switch Role / Logout',
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: tabs[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'Classes',
          ),
          NavigationDestination(
            icon: Icon(Icons.how_to_reg_outlined),
            selectedIcon: Icon(Icons.how_to_reg),
            label: 'Attendance',
          ),
          NavigationDestination(
            icon: Icon(Icons.post_add_outlined),
            selectedIcon: Icon(Icons.post_add),
            label: 'Announce',
          ),
        ],
      ),
    );
  }

  Widget _buildClassesTab(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.slots.length,
      itemBuilder: (context, index) {
        final slot = widget.slots[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${slot.subjectName} (${slot.room})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text('Status: ${slot.status.name}'),
                if (slot.changeNote != null) Text('Note: ${slot.changeNote}'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => widget.onUpdateSlotStatus(
                        slot.id,
                        TimetableStatus.rescheduled,
                        'Time/room updated by faculty',
                      ),
                      child: const Text('Mark Rescheduled'),
                    ),
                    OutlinedButton(
                      onPressed: () => widget.onUpdateSlotStatus(
                        slot.id,
                        TimetableStatus.cancelled,
                        'Class cancelled by faculty',
                      ),
                      child: const Text('Cancel Class'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttendanceTab(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.attendance.length,
      itemBuilder: (context, index) {
        final item = widget.attendance[index];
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
                const SizedBox(height: 4),
                Text(
                  'Current: ${item.attendedClasses}/${item.totalClasses} '
                  '(${item.percentage.toStringAsFixed(1)}%)',
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilledButton.tonal(
                      onPressed: () =>
                          widget.onRecordClassAttendance(item.subjectId, true),
                      child: const Text('+1 Attended'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () =>
                          widget.onRecordClassAttendance(item.subjectId, false),
                      child: const Text('+1 Missed'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPostNoticeTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Publish Announcement',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noticeTitleController,
          decoration: const InputDecoration(
            labelText: 'Title',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noticeBodyController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Announcement details',
            border: OutlineInputBorder(),
          ),
        ),
        SwitchListTile(
          value: _noticeUrgent,
          onChanged: (v) => setState(() => _noticeUrgent = v),
          title: const Text('Mark as Urgent'),
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            final title = _noticeTitleController.text.trim();
            final body = _noticeBodyController.text.trim();
            if (title.isEmpty || body.isEmpty) return;

            widget.onAddAnnouncement(
              Announcement(
                id: 'ann_${DateTime.now().millisecondsSinceEpoch}',
                title: title,
                body: body,
                authorName: widget.userIdentifier,
                postedAt: DateTime.now(),
                isUrgent: _noticeUrgent,
              ),
            );
            _noticeTitleController.clear();
            _noticeBodyController.clear();
            setState(() => _noticeUrgent = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Announcement published')),
            );
          },
          child: const Text('Post Announcement'),
        ),
      ],
    );
  }
}
