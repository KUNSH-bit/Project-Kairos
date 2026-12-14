import 'package:material_ui/material_ui.dart';

import '../models/announcement.dart';
import '../models/assignment.dart';
import '../models/subject_attendance.dart';
import '../models/timetable_slot.dart';
import '../models/user_profile.dart';
import '../widgets/account_sidebar_drawer.dart';
import '../widgets/green_attendance_circle.dart';
import '../widgets/profile_avatar_button.dart';
import '../widgets/profile_tab_view.dart';

class StudentShell extends StatefulWidget {
  final UserProfile profile;
  final ThemeMode themeMode;
  final ValueChanged<bool> onToggleDarkMode;
  final int reminderLeadMinutes;
  final List<TimetableSlot> slots;
  final List<SubjectAttendance> attendance;
  final List<Assignment> assignments;
  final ValueChanged<String> onToggleAssignmentDone;
  final List<Announcement> announcements;
  final VoidCallback onOpenVirtualId;
  final VoidCallback onOpenSettings;
  final String? impersonatingAdminName;
  final VoidCallback? onExitImpersonation;

  const StudentShell({
    super.key,
    required this.profile,
    required this.themeMode,
    required this.onToggleDarkMode,
    required this.reminderLeadMinutes,
    required this.slots,
    required this.attendance,
    required this.assignments,
    required this.onToggleAssignmentDone,
    required this.announcements,
    required this.onOpenVirtualId,
    required this.onOpenSettings,
    this.impersonatingAdminName,
    this.onExitImpersonation,
  });

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  int _selectedWeekday = DateTime.now().weekday;

  String _formatTime(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$minute $period';
  }

  String _weekdayShortLabel(int weekday) {
    const names = {
      1: 'Mon',
      2: 'Tue',
      3: 'Wed',
      4: 'Thu',
      5: 'Fri',
      6: 'Sat',
      7: 'Sun',
    };
    final base = names[weekday] ?? 'Day';
    return weekday == DateTime.now().weekday ? '$base (Today)' : base;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _buildTimetableAndNoticesTab(context),
      _buildAttendanceTab(context),
      _buildAssignmentsTab(context),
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
        title: const Text('Student Portal'),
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
            icon: Icon(Icons.table_chart_outlined),
            selectedIcon: Icon(Icons.table_chart),
            label: 'Timetable',
          ),
          NavigationDestination(
            icon: Icon(Icons.donut_large_outlined),
            selectedIcon: Icon(Icons.donut_large),
            label: 'Attendance',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Assignments',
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

  Widget _buildTimetableAndNoticesTab(BuildContext context) {
    final daySlots = widget.slots
        .where((s) => s.startTime.weekday == _selectedWeekday)
        .toList();
    final activeSlots = daySlots.isNotEmpty ? daySlots : widget.slots;

    final daySubjectNames = activeSlots.map((s) => s.subjectName).toSet();
    final relatedNotices = widget.announcements
        .where(
          (a) =>
              a.subjectName != null && daySubjectNames.contains(a.subjectName),
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Reminder ${widget.reminderLeadMinutes} min before class',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(7, (idx) {
              final weekday = idx + 1;
              final selected = weekday == _selectedWeekday;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_weekdayShortLabel(weekday)),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedWeekday = weekday),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  columnSpacing: 16,
                  horizontalMargin: 12,
                  columns: const [
                    DataColumn(label: Text('Time')),
                    DataColumn(label: Text('Subject')),
                    DataColumn(label: Text('Room')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: [
                    for (final slot in activeSlots)
                      DataRow(
                        cells: [
                          DataCell(
                            Text(
                              '${_formatTime(slot.startTime)} - ${_formatTime(slot.endTime)}',
                            ),
                          ),
                          DataCell(
                            SizedBox(
                              width: 130,
                              child: Text(
                                slot.subjectName,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                            ),
                          ),
                          DataCell(Text(slot.room)),
                          DataCell(
                            SizedBox(
                              width: 140,
                              child: Text(
                                slot.changeNote ?? slot.status.name,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                                style: TextStyle(
                                  fontWeight:
                                      slot.status == TimetableStatus.scheduled
                                      ? FontWeight.normal
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Text(
          'Notices for ${_weekdayShortLabel(_selectedWeekday)} Subjects',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (relatedNotices.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('No notices for these subjects on the selected day.'),
            ),
          )
        else
          for (final notice in relatedNotices)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(
                  notice.isUrgent
                      ? Icons.priority_high
                      : Icons.campaign_outlined,
                ),
                title: Text(notice.title),
                subtitle: Text('${notice.subjectName} • ${notice.body}'),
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
        final safeBunks = item.maxBunksAllowed(minPercentage: 75.0);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                GreenAttendanceCircle(percentage: item.percentage, size: 68),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.courseCode} • ${item.subjectName}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Attended ${item.attendedClasses}/${item.totalClasses} • '
                        'Safe bunks (75%): $safeBunks',
                      ),
                    ],
                  ),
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
            subtitle: Text('${asg.subjectName}\n${asg.description}'),
            isThreeLine: true,
          ),
        );
      },
    );
  }
}
