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

void main() {
  runApp(const AttendanceCompanionApp());
}

class AttendanceCompanionApp extends StatefulWidget {
  const AttendanceCompanionApp({super.key});

  @override
  State<AttendanceCompanionApp> createState() => _AttendanceCompanionAppState();
}

class _AttendanceCompanionAppState extends State<AttendanceCompanionApp> {
  UserRole? _activeRole;
  String _userIdentifier = '';
  int _reminderLeadMinutes = 15;

  List<SubjectAttendance> _attendance = SampleData.attendanceList();
  List<TimetableSlot> _slots = SampleData.timetableSlots();
  List<Assignment> _assignments = SampleData.assignments();
  List<Announcement> _announcements = SampleData.announcements();

  void _handleLogin(UserRole role, String identifier) {
    setState(() {
      _activeRole = role;
      _userIdentifier = identifier;
    });
  }

  void _handleLogout() {
    setState(() {
      _activeRole = null;
      _userIdentifier = '';
    });
  }

  void _handleToggleAssignment(String assignmentId) {
    setState(() {
      _assignments = _assignments.map((item) {
        if (item.id != assignmentId) return item;
        return item.copyWith(isCompletedLocally: !item.isCompletedLocally);
      }).toList();
    });
  }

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

  void _handleAddAnnouncement(Announcement announcement) {
    setState(() {
      _announcements = [announcement, ..._announcements];
    });
  }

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
        onReminderLeadChanged: (mins) =>
            setState(() => _reminderLeadMinutes = mins),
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
