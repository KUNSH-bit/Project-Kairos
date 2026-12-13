import '../models/announcement.dart';
import '../models/assignment.dart';
import '../models/student_roster_item.dart';
import '../models/subject_attendance.dart';
import '../models/timetable_slot.dart';
import '../models/user_profile.dart';
import '../models/user_role.dart';

class SampleData {
  static const UserProfile demoStudent = UserProfile(
    id: 'usr_stu_1',
    fullName: 'Aarav Mehta',
    age: 19,
    rollOrFacultyId: '24CS1042',
    gender: 'Male',
    department: 'Computer Science & Engineering',
    role: UserRole.student,
  );

  static const UserProfile demoProfessor = UserProfile(
    id: 'usr_prof_1',
    fullName: 'Dr. Kavita Rao',
    age: 41,
    rollOrFacultyId: 'FAC-CS-019',
    gender: 'Female',
    department: 'Computer Science & Engineering',
    role: UserRole.professor,
  );

  static const UserProfile demoAdmin = UserProfile(
    id: 'usr_adm_1',
    fullName: 'Vikramaditya Sen',
    age: 36,
    rollOrFacultyId: 'ADM-001',
    gender: 'Male',
    department: 'Academic Operations',
    role: UserRole.admin,
  );

  static List<UserProfile> directoryUsers() => const [
    demoStudent,
    UserProfile(
      id: 'usr_stu_2',
      fullName: 'Ananya Nair',
      age: 19,
      rollOrFacultyId: '24CS1088',
      gender: 'Female',
      department: 'Computer Science & Engineering',
      role: UserRole.student,
    ),
    demoProfessor,
    UserProfile(
      id: 'usr_prof_2',
      fullName: 'Prof. Rajesh Verma',
      age: 46,
      rollOrFacultyId: 'FAC-CS-007',
      gender: 'Male',
      department: 'Computer Science & Engineering',
      role: UserRole.professor,
    ),
  ];

  static List<StudentRosterItem> rosterForSubject(String subjectId) {
    return const [
      StudentRosterItem(
        studentId: 'usr_stu_1',
        fullName: 'Aarav Mehta',
        rollNumber: '24CS1042',
      ),
      StudentRosterItem(
        studentId: 'usr_stu_2',
        fullName: 'Ananya Nair',
        rollNumber: '24CS1088',
      ),
      StudentRosterItem(
        studentId: 'usr_stu_3',
        fullName: 'Rohan Kulkarni',
        rollNumber: '24CS1104',
      ),
      StudentRosterItem(
        studentId: 'usr_stu_4',
        fullName: 'Meera Iyer',
        rollNumber: '24CS1121',
      ),
    ];
  }

  // Keep attendanceList(), timetableSlots(), assignments(), and announcements()
  // from Stage 3 below this point.
  static List<SubjectAttendance> attendanceList() {
    final now = DateTime.now();
    return [
      SubjectAttendance(
        subjectId: 'sub_1',
        subjectName: 'Data Structures & Algorithms',
        courseCode: 'CS201',
        attendedClasses: 22,
        totalClasses: 28,
        lastUpdated: now.subtract(const Duration(hours: 3)),
      ),
      SubjectAttendance(
        subjectId: 'sub_2',
        subjectName: 'Database Management Systems',
        courseCode: 'CS203',
        attendedClasses: 19,
        totalClasses: 24,
        lastUpdated: now.subtract(const Duration(hours: 6)),
      ),
      SubjectAttendance(
        subjectId: 'sub_3',
        subjectName: 'Operating Systems',
        courseCode: 'CS205',
        attendedClasses: 14,
        totalClasses: 21,
        lastUpdated: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<TimetableSlot> timetableSlots() {
    final now = DateTime.now();
    DateTime at(int hour, int minute) =>
        DateTime(now.year, now.month, now.day, hour, minute);

    return [
      TimetableSlot(
        id: 'slot_1',
        subjectId: 'sub_1',
        subjectName: 'Data Structures & Algorithms',
        room: 'LH-102',
        professorName: 'Dr. R. Sharma',
        startTime: at(9, 0),
        endTime: at(10, 0),
        status: TimetableStatus.scheduled,
      ),
      TimetableSlot(
        id: 'slot_2',
        subjectId: 'sub_2',
        subjectName: 'Database Management Systems',
        room: 'Lab-2',
        professorName: 'Prof. A. Verma',
        startTime: at(11, 30),
        endTime: at(12, 30),
        status: TimetableStatus.rescheduled,
        changeNote: 'Moved to 11:30 AM in Lab-2',
      ),
      TimetableSlot(
        id: 'slot_3',
        subjectId: 'sub_3',
        subjectName: 'Operating Systems',
        room: 'LH-204',
        professorName: 'Dr. S. Nair',
        startTime: at(14, 0),
        endTime: at(15, 0),
        status: TimetableStatus.cancelled,
        changeNote: 'Cancelled today',
      ),
    ];
  }

  static List<Assignment> assignments() {
    final now = DateTime.now();
    return [
      Assignment(
        id: 'asg_1',
        subjectId: 'sub_1',
        subjectName: 'Data Structures & Algorithms',
        title: 'Balanced Trees & Heap Practice Set',
        description:
            'Implement min-heap operations and submit complexity notes.',
        dueDate: now.add(const Duration(days: 2)),
      ),
      Assignment(
        id: 'asg_2',
        subjectId: 'sub_2',
        subjectName: 'Database Management Systems',
        title: 'Normalization & SQL Joins Lab',
        description:
            'Convert unnormalized schema to 3NF and write 6 join queries.',
        dueDate: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static List<Announcement> announcements() {
    final now = DateTime.now();
    return [
      Announcement(
        id: 'ann_1',
        title: 'Mid-Sem Lab Evaluation Schedule',
        body: 'Bring college ID and lab record files 10 minutes early.',
        authorName: 'Academic Office',
        subjectName: 'Database Management Systems',
        postedAt: now.subtract(const Duration(hours: 2)),
        isUrgent: true,
      ),
      Announcement(
        id: 'ann_2',
        title: 'Extra Problem-Solving Session',
        body: 'Optional graph traversal doubt session on Friday afternoon.',
        authorName: 'Dr. R. Sharma',
        subjectName: 'Data Structures & Algorithms',
        postedAt: now.subtract(const Duration(days: 1)),
      ),
      Announcement(
        id: 'ann_3',
        title: 'Campus Wi-Fi Maintenance',
        body: 'Network upgrade scheduled tonight from 1:00 AM to 3:00 AM.',
        authorName: 'IT Desk',
        subjectName: null,
        postedAt: now.subtract(const Duration(hours: 5)),
      ),
    ];
  }
}
