import 'package:material_ui/material_ui.dart';

import 'data/sample_data.dart';
import 'models/announcement.dart';
import 'models/assignment.dart';
import 'models/student_roster_item.dart';
import 'models/subject_attendance.dart';
import 'models/timetable_slot.dart';
import 'models/user_profile.dart';
import 'models/user_role.dart';
import 'screens/admin_console_screen.dart';
import 'screens/login_screen.dart';
import 'screens/professor_shell.dart';
import 'screens/settings_screen.dart';
import 'screens/student_shell.dart';
import 'screens/virtual_id_screen.dart';

void main() {
  runApp(const AttendanceCompanionApp());
}

class AttendanceCompanionApp extends StatefulWidget {
  const AttendanceCompanionApp({super.key});

  @override
  State<AttendanceCompanionApp> createState() => _AttendanceCompanionAppState();
}

class _AttendanceCompanionAppState extends State<AttendanceCompanionApp> {
  ThemeMode _themeMode = ThemeMode.system;
  int _reminderLeadMinutes = 15;

  UserProfile? _loggedInProfile;
  UserProfile? _impersonatingUser;

  List<UserProfile> _directoryUsers = SampleData.directoryUsers();
  List<SubjectAttendance> _attendance = SampleData.attendanceList();
  List<TimetableSlot> _slots = SampleData.timetableSlots();
  List<Assignment> _assignments = SampleData.assignments();
  List<Announcement> _announcements = SampleData.announcements();
  List<StudentRosterItem> _roster = SampleData.rosterForSubject('sub_1');

  UserProfile? get _effectiveProfile => _impersonatingUser ?? _loggedInProfile;

  UserProfile _resolveProfileForLogin(UserRole role, String identifier) {
    final normalized = identifier.trim().toLowerCase();

    if (role == UserRole.admin) {
      return SampleData.demoAdmin.copyWith(
        rollOrFacultyId: identifier.trim().isEmpty
            ? SampleData.demoAdmin.rollOrFacultyId
            : identifier.trim(),
      );
    }

    for (final user in _directoryUsers) {
      if (user.role == role &&
          (user.rollOrFacultyId.toLowerCase() == normalized ||
              user.fullName.toLowerCase() == normalized)) {
        return user;
      }
    }

    final fallbackBase = role == UserRole.professor
        ? SampleData.demoProfessor
        : SampleData.demoStudent;
    final cleanId = identifier.trim().isEmpty
        ? fallbackBase.rollOrFacultyId
        : identifier.trim();

    return fallbackBase.copyWith(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      fullName: cleanId,
      rollOrFacultyId: cleanId,
    );
  }

  void _handleLogin(UserRole role, String identifier) {
    setState(() {
      _impersonatingUser = null;
      _loggedInProfile = _resolveProfileForLogin(role, identifier);
    });
  }

  void _handleSignOut() {
    setState(() {
      _impersonatingUser = null;
      _loggedInProfile = null;
    });
  }

  void _handleImpersonateUser(UserProfile target) {
    setState(() {
      _impersonatingUser = target;
    });
  }

  void _handleExitImpersonation() {
    setState(() {
      _impersonatingUser = null;
    });
  }

  void _handleToggleDarkMode(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _handleAvatarChanged(String? newPath) {
    final current = _effectiveProfile;
    if (current == null) return;

    final updated = current.copyWith(avatarPath: newPath);
    setState(() {
      if (_impersonatingUser != null) {
        _impersonatingUser = updated;
      } else {
        _loggedInProfile = updated;
      }
      _directoryUsers = _directoryUsers.map((u) {
        return u.id == updated.id ? updated : u;
      }).toList();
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

  void _handleSubmitAbsentList(
    String subjectId,
    List<String> absentStudentIds,
  ) {
    final absentSet = absentStudentIds.toSet();
    final totalStudents = _roster.length;
    final presentStudents = totalStudents - absentSet.length < 0
        ? 0
        : totalStudents - absentSet.length;

    setState(() {
      _roster = _roster.map((item) {
        return item.copyWith(isAbsent: absentSet.contains(item.studentId));
      }).toList();

      if (totalStudents > 0) {
        final avgAttendedDelta = (presentStudents / totalStudents).round();
        _attendance = _attendance.map((sub) {
          if (sub.subjectId != subjectId) return sub;
          return sub.copyWith(
            attendedClasses: sub.attendedClasses + avgAttendedDelta,
            totalClasses: sub.totalClasses + 1,
            lastUpdated: DateTime.now(),
          );
        }).toList();
      }
    });
  }

  void _handleAddAnnouncement(Announcement announcement) {
    setState(() {
      _announcements = [announcement, ..._announcements];
    });
  }

  void _openVirtualId(BuildContext context, UserProfile profile) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VirtualIdScreen(profile: profile)),
    );
  }

  void _openSettings(BuildContext context, UserProfile profile) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          profile: profile,
          themeMode: _themeMode,
          onThemeModeChanged: (mode) => setState(() => _themeMode = mode),
          reminderLeadMinutes: _reminderLeadMinutes,
          onReminderLeadChanged: (mins) =>
              setState(() => _reminderLeadMinutes = mins),
          onAvatarChanged: _handleAvatarChanged,
          onSignOut: _handleSignOut,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Attendance Companion',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: Builder(
        builder: (context) {
          final active = _effectiveProfile;
          if (active == null) {
            return LoginScreen(onLogin: _handleLogin);
          }

          if (active.role == UserRole.admin && _impersonatingUser == null) {
            return AdminConsoleScreen(
              adminProfile: active,
              users: _directoryUsers,
              onImpersonateUser: _handleImpersonateUser,
              onOpenVirtualId: () => _openVirtualId(context, active),
              onOpenSettings: () => _openSettings(context, active),
            );
          }

          if (active.role == UserRole.professor) {
            return ProfessorShell(
              profile: active,
              themeMode: _themeMode,
              onToggleDarkMode: _handleToggleDarkMode,
              slots: _slots,
              onUpdateSlotStatus: _handleUpdateSlotStatus,
              attendance: _attendance,
              roster: _roster,
              onSubmitAbsentList: _handleSubmitAbsentList,
              onAddAnnouncement: _handleAddAnnouncement,
              onOpenVirtualId: () => _openVirtualId(context, active),
              onOpenSettings: () => _openSettings(context, active),
              impersonatingAdminName: _impersonatingUser != null
                  ? _loggedInProfile?.fullName
                  : null,
              onExitImpersonation: _impersonatingUser != null
                  ? _handleExitImpersonation
                  : null,
            );
          }

          return StudentShell(
            profile: active,
            themeMode: _themeMode,
            onToggleDarkMode: _handleToggleDarkMode,
            reminderLeadMinutes: _reminderLeadMinutes,
            slots: _slots,
            attendance: _attendance,
            assignments: _assignments,
            onToggleAssignmentDone: _handleToggleAssignment,
            announcements: _announcements,
            onOpenVirtualId: () => _openVirtualId(context, active),
            onOpenSettings: () => _openSettings(context, active),
            impersonatingAdminName: _impersonatingUser != null
                ? _loggedInProfile?.fullName
                : null,
            onExitImpersonation: _impersonatingUser != null
                ? _handleExitImpersonation
                : null,
          );
        },
      ),
    );
  }
}
