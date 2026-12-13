import '../models/announcement.dart';
import '../models/assignment.dart';
import '../models/subject_attendance.dart';
import '../models/timetable_slot.dart';

class SampleData {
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
        changeNote: 'Moved from 10:30 AM to 11:30 AM; now in Lab-2',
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
        changeNote: 'Cancelled today due to department seminar',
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
    ];
  }
}
