import 'package:material_ui/material_ui.dart';

import '../models/announcement.dart';
import '../models/student_roster_item.dart';
import '../models/subject_attendance.dart';
import '../models/timetable_slot.dart';
import '../models/user_profile.dart';
import '../widgets/account_sidebar_drawer.dart';
import '../widgets/profile_avatar_button.dart';
import '../widgets/profile_tab_view.dart';

class ProfessorShell extends StatefulWidget {
  final UserProfile profile;
  final ThemeMode themeMode;
  final ValueChanged<bool> onToggleDarkMode;
  final List<TimetableSlot> slots;
  final void Function(String slotId, TimetableStatus status, String? note)
  onUpdateSlotStatus;
  final List<SubjectAttendance> attendance;
  final List<StudentRosterItem> roster;
  final void Function(String subjectId, List<String> absentStudentIds)
  onSubmitAbsentList;
  final void Function(Announcement announcement) onAddAnnouncement;
  final VoidCallback onOpenVirtualId;
  final VoidCallback onOpenSettings;
  final String? impersonatingAdminName;
  final VoidCallback? onExitImpersonation;

  const ProfessorShell({
    super.key,
    required this.profile,
    required this.themeMode,
    required this.onToggleDarkMode,
    required this.slots,
    required this.onUpdateSlotStatus,
    required this.attendance,
    required this.roster,
    required this.onSubmitAbsentList,
    required this.onAddAnnouncement,
    required this.onOpenVirtualId,
    required this.onOpenSettings,
    this.impersonatingAdminName,
    this.onExitImpersonation,
  });

  @override
  State<ProfessorShell> createState() => _ProfessorShellState();
}

class _ProfessorShellState extends State<ProfessorShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  late String _selectedSubjectId;
  late Set<String> _absentStudentIds;
  String _searchQuery = '';

  final _noticeTitleController = TextEditingController();
  final _noticeBodyController = TextEditingController();
  bool _noticeUrgent = false;

  @override
  void initState() {
    super.initState();
    _selectedSubjectId = widget.attendance.isNotEmpty
        ? widget.attendance.first.subjectId
        : 'sub_1';
    _absentStudentIds = widget.roster
        .where((r) => r.isAbsent)
        .map((r) => r.studentId)
        .toSet();
  }

  @override
  void dispose() {
    _noticeTitleController.dispose();
    _noticeBodyController.dispose();
    super.dispose();
  }

  Future<void> _openRescheduleDialog(
    BuildContext context,
    TimetableSlot slot,
  ) async {
    DateTime pickedDate = slot.startTime;
    TimeOfDay startTime = TimeOfDay.fromDateTime(slot.startTime);
    TimeOfDay endTime = TimeOfDay.fromDateTime(slot.endTime);
    bool decideLater = false;

    final result =
        await showDialog <Map<String, String>>
        (
          context: context,
          builder: (ctx) {
            return StatefulBuilder(
              builder: (ctx, setDialogState) {
                String fmtTime(TimeOfDay t) {
                  final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
                  final m = t.minute.toString().padLeft(2, '0');
                  final p = t.period == DayPeriod.am ? 'AM' : 'PM';
                  return '$h:$m $p';
                }

                return AlertDialog(
                  title: Text('Reschedule ${slot.subjectName}'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: decideLater,
                        onChanged: (v) =>
                            setDialogState(() => decideLater = v ?? false),
                        title: const Text('Decide time & date later'),
                      ),
                      if (!decideLater) ...[
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final d = await showDatePicker(
                              context: ctx,
                              initialDate: pickedDate,
                              firstDate: DateTime.now().subtract(
                                const Duration(days: 1),
                              ),
                              lastDate: DateTime.now().add(
                                const Duration(days: 180),
                              ),
                            );
                            if (d != null) {
                              setDialogState(() => pickedDate = d);
                            }
                          },
                          icon: const Icon(Icons.calendar_month),
                          label: Text(
                            'Date: ${pickedDate.day}/${pickedDate.month}/${pickedDate.year}',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final t = await showTimePicker(
                                    context: ctx,
                                    initialTime: startTime,
                                  );
                                  if (t != null) {
                                    setDialogState(() => startTime = t);
                                  }
                                },
                                child: Text('Start: ${fmtTime(startTime)}'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final t = await showTimePicker(
                                    context: ctx,
                                    initialTime: endTime,
                                  );
                                  if (t != null) {
                                    setDialogState(() => endTime = t);
                                  }
                                },
                                child: Text('End: ${fmtTime(endTime)}'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () {
                        if (decideLater) {
                          Navigator.pop(ctx, {
                            'note':
                                'Rescheduled - new date & time to be announced',
                          });
                        } else {
                          Navigator.pop(ctx, {
                            'note':
                                'Moved to ${pickedDate.day}/${pickedDate.month} at ${fmtTime(startTime)}',
                          });
                        }
                      },
                      child: const Text('Save'),
                    ),
                  ],
                );
              },
            );
          },
        );

    if (result == null) return;
    widget.onUpdateSlotStatus(
      slot.id,
      TimetableStatus.rescheduled,
      result['note'] as String?,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildRollCallTab(context),
      _buildClassesTab(context),
      _buildNoticeTab(context),
      ProfileTabView(
        profile: widget.profile,
        themeMode: widget.themeMode,
        onToggleDarkMode: widget.onToggleDarkMode,
        onOpenVirtualId: widget.onOpenVirtualId,
        onOpenSettings: widget.onOpenSettings,
      ),
    ];

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('Professor Portal'),
        actions: [
          ProfileAvatar(
            name: widget.profile.fullName,
            avatarPath: widget.profile.avatarPath,
            radius: 18,
            onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      endDrawer: AccountSidebarDrawer(
        profile: widget.profile,
        onOpenVirtualId: widget.onOpenVirtualId,
        onOpenSettings: widget.onOpenSettings,
      ),
      body: Column(
        children: [
          if (widget.impersonatingAdminName != null)
            MaterialBanner(
              content: Text(
                'Admin viewing as ${widget.profile.fullName} (${widget.profile.rollOrFacultyId})',
              ),
              actions: [
                TextButton(
                  onPressed: widget.onExitImpersonation,
                  child: const Text('Exit'),
                ),
              ],
            ),
          Expanded(child: tabs[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.how_to_reg_outlined),
            selectedIcon: Icon(Icons.how_to_reg),
            label: 'Roll Call',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule),
            label: 'Classes',
          ),
          NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: 'Notices',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildRollCallTab(BuildContext context) {
    final q = _searchQuery.trim().toLowerCase();
    final filtered = widget.roster.where((student) {
      if (q.isEmpty) return true;
      return student.fullName.toLowerCase().contains(q) ||
          student.rollNumber.toLowerCase().contains(q);
    }).toList();

    final presentCount = widget.roster.length - _absentStudentIds.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedSubjectId,
                decoration: const InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(),
                ),
                items: widget.attendance
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.subjectId,
                        child: Text('${s.courseCode} • ${s.subjectName}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedSubjectId = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Search by name or roll number',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tap student to mark Absent (rest = Present)'),
                  Text(
                    'Present: $presentCount • Absent: ${_absentStudentIds.length}',
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final student = filtered[index];
              final isAbsent = _absentStudentIds.contains(student.studentId);

              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () {
                    setState(() {
                      if (isAbsent) {
                        _absentStudentIds.remove(student.studentId);
                      } else {
                        _absentStudentIds.add(student.studentId);
                      }
                    });
                  },
                  title: Text(student.fullName),
                  subtitle: Text('Roll No: ${student.rollNumber}'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: isAbsent
                          ? Colors.red.withValues(alpha: 0.16)
                          : Colors.green.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isAbsent
                            ? Colors.red.shade600
                            : Colors.green.shade600,
                      ),
                    ),
                    child: Text(
                      isAbsent ? 'ABSENT' : 'PRESENT',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isAbsent
                            ? Colors.red.shade800
                            : Colors.green.shade800,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                widget.onSubmitAbsentList(
                  _selectedSubjectId,
                  _absentStudentIds.toList(),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Saved attendance (${_absentStudentIds.length} absent, rest present)',
                    ),
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Submit Attendance'),
              ),
            ),
          ),
        ),
      ],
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
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${slot.subjectName} (${slot.room})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text('Status: ${slot.status.name}'),
                if (slot.changeNote != null) Text('Note: ${slot.changeNote}'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => _openRescheduleDialog(context, slot),
                      child: const Text('Reschedule'),
                    ),
                    OutlinedButton(
                      onPressed: () => widget.onUpdateSlotStatus(
                        slot.id,
                        TimetableStatus.cancelled,
                        'Cancelled today',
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

  Widget _buildNoticeTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _noticeTitleController,
          decoration: const InputDecoration(
            labelText: 'Notice title',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noticeBodyController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Notice message',
            border: OutlineInputBorder(),
          ),
        ),
        SwitchListTile(
          value: _noticeUrgent,
          onChanged: (v) => setState(() => _noticeUrgent = v),
          title: const Text('Urgent notice'),
        ),
        FilledButton(
          onPressed: () {
            final t = _noticeTitleController.text.trim();
            final b = _noticeBodyController.text.trim();
            if (t.isEmpty || b.isEmpty) return;
            widget.onAddAnnouncement(
              Announcement(
                id: 'ann_${DateTime.now().millisecondsSinceEpoch}',
                title: t,
                body: b,
                authorName: widget.profile.fullName,
                postedAt: DateTime.now(),
                isUrgent: _noticeUrgent,
              ),
            );
            _noticeTitleController.clear();
            _noticeBodyController.clear();
            setState(() => _noticeUrgent = false);
          },
          child: const Text('Publish Notice'),
        ),
      ],
    );
  }
}
