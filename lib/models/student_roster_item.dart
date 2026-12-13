class StudentRosterItem {
  final String studentId;
  final String fullName;
  final String rollNumber;
  final bool isAbsent;

  const StudentRosterItem({
    required this.studentId,
    required this.fullName,
    required this.rollNumber,
    this.isAbsent = false,
  });

  StudentRosterItem copyWith({
    String? studentId,
    String? fullName,
    String? rollNumber,
    bool? isAbsent,
  }) {
    return StudentRosterItem(
      studentId: studentId ?? this.studentId,
      fullName: fullName ?? this.fullName,
      rollNumber: rollNumber ?? this.rollNumber,
      isAbsent: isAbsent ?? this.isAbsent,
    );
  }
}
