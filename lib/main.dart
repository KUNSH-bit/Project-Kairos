import 'package:material_ui/material_ui.dart';

import 'data/sample_data.dart';
import 'models/announcement.dart';
import 'models/assignment.dart';
import 'models/subject_attendance.dart';
import 'models/timetable_slot.dart';
import 'models/user_role.dart';
import 'screens/login_screen.dart';
import 'screens/professor_shell.dart';
import 'screens/student_shell.dart';
import 'services/api_client.dart';
import 'services/reminder_service.dart';

void main() {
  runApp(const AttendanceCompanionApp());
}

class AttendanceCompanionApp extends StatefulWidget {
  const AttendanceCompanionApp({super.key});

  @override
  State<AttendanceCompanionApp> createState() => _AttendanceCompanionAppState();
}

class _AttendanceCompanionAppState extends State<AttendanceCompanionApp> {
  // Services
  final ApiClient _apiClient = ApiClient(baseUrl: 'http://10.0.2.2:8000');

  final ReminderService _reminderService = ReminderService();

  // User state
  UserRole? _activeRole;
  String _userIdentifier = '';

  // Reminder settings
  int _reminderLeadMinutes = 15;

  // Application data (Sample fallback data)
  List<SubjectAttendance> _attendance = SampleData.attendanceList();

  List<TimetableSlot> _slots = SampleData.timetableSlots();

  List<Assignment> _assignments = SampleData.assignments();

  List<Announcement> _announcements = SampleData.announcements();

  @override
  void initState() {
    super.initState();
    _refreshAllFromApi();
  }

  // Refresh all application data from API
  Future<void> _refreshAllFromApi() async {
    try {
      final results = await Future.wait([
        _apiClient.fetchTimetable(),
        _apiClient.fetchAttendance(),
        _apiClient.fetchAssignments(),
        _apiClient.fetchAnnouncements(),
      ]);

      if (!mounted) return;

      final updatedSlots = results[0] as List<TimetableSlot>;

      setState(() {
        _slots = updatedSlots;
        _attendance = results[1] as List<SubjectAttendance>;
        _assignments = results[2] as List<Assignment>;
        _announcements = results[3] as List<Announcement>;
      });

      await _reminderService.syncClassReminders(
        slots: _slots,
        leadMinutes: _reminderLeadMinutes,
      );
    } catch (e) {
      debugPrint('API refresh failed: $e');
    }
  }

  // Login
  void _handleLogin(UserRole role, String identifier) {
    setState(() {
      _activeRole = role;
      _userIdentifier = identifier;
    });
  }

  // Logout
  void _handleLogout() {
    setState(() {
      _activeRole = null;
      _userIdentifier = '';
    });
  }

  // Toggle assignment completion
  void _handleToggleAssignment(String assignmentId) {
    setState(() {
      _assignments = _assignments.map((item) {
        if (item.id != assignmentId) return item;

        return item.copyWith(isCompletedLocally: !item.isCompletedLocally);
      }).toList();
    });
  }

  // Update timetable slot status
  void _handleUpdateSlotStatus(
    String slotId,
    TimetableStatus status,
    String? note,
  ) {
    setState(() {
      _slots = _slots.map((slot) {
        if (slot.id != slotId) return slot;

        return slot.copyWith(status: status, changeNote: note);
      }).toList();
    });
  }

  // Record attendance
  void _handleRecordAttendance(String subjectId, bool attended) {
    setState(() {
      _attendance = _attendance.map((sub) {
        if (sub.subjectId != subjectId) return sub;

        return sub.copyWith(
          attendedClasses: attended
              ? sub.attendedClasses + 1
              : sub.attendedClasses,
          totalClasses: sub.totalClasses + 1,
          lastUpdated: DateTime.now(),
        );
      }).toList();
    });
  }

  // Add announcement
  void _handleAddAnnouncement(Announcement announcement) {
    setState(() {
      _announcements = [announcement, ..._announcements];
    });
  }

  // Add assignment
  void _handleAddAssignment(Assignment assignment) {
    setState(() {
      _assignments = [assignment, ..._assignments];
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget home;

    if (_activeRole == null) {
      home = LoginScreen(onLogin: _handleLogin);
    } else if (_activeRole == UserRole.student) {
      home = StudentShell(
        userIdentifier: _userIdentifier,
        reminderLeadMinutes: _reminderLeadMinutes,
        onReminderLeadChanged: (mins) {
          setState(() {
            _reminderLeadMinutes = mins;
          });
        },
        slots: _slots,
        attendance: _attendance,
        assignments: _assignments,
        onToggleAssignmentDone: _handleToggleAssignment,
        announcements: _announcements,
        onLogout: _handleLogout,
      );
    } else {
      home = ProfessorShell(
        userIdentifier: _userIdentifier,
        slots: _slots,
        onUpdateSlotStatus: _handleUpdateSlotStatus,
        attendance: _attendance,
        onRecordClassAttendance: _handleRecordAttendance,
        onAddAnnouncement: _handleAddAnnouncement,
        onAddAssignment: _handleAddAssignment,
        onLogout: _handleLogout,
      );
    }

    return MaterialApp(
      title: 'Attendance Companion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: home,
    );
  }
}
