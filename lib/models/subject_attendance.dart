class SubjectAttendance {
  final String subjectId;
  final String subjectName;
  final String courseCode;
  final int attendedClasses;
  final int totalClasses;
  final DateTime lastUpdated;

  const SubjectAttendance({
    required this.subjectId,
    required this.subjectName,
    required this.courseCode,
    required this.attendedClasses,
    required this.totalClasses,
    required this.lastUpdated,
  });

  /// Returns percentage from 0.0 to 100.0 (0.0 when no classes have occurred).
  double get percentage {
    if (totalClasses <= 0) return 0.0;
    return (attendedClasses / totalClasses) * 100.0;
  }

  /// Maximum additional classes a student can miss while staying at or above
  /// [minPercentage] (default 75.0%). Returns 0 if already below threshold.
  int maxBunksAllowed({double minPercentage = 75.0}) {
    if (totalClasses <= 0) return 0;
    final threshold = minPercentage / 100.0;
    if (threshold <= 0.0) return 999999;
    if (threshold >= 1.0) return 0;

    // Solve (attendedClasses) / (totalClasses + bunks) >= threshold
    final maxTotal = (attendedClasses / threshold).floor();
    final allowedBunks = maxTotal - totalClasses;
    return allowedBunks > 0 ? allowedBunks : 0;
  }

  SubjectAttendance copyWith({
    String? subjectId,
    String? subjectName,
    String? courseCode,
    int? attendedClasses,
    int? totalClasses,
    DateTime? lastUpdated,
  }) {
    return SubjectAttendance(
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
      courseCode: courseCode ?? this.courseCode,
      attendedClasses: attendedClasses ?? this.attendedClasses,
      totalClasses: totalClasses ?? this.totalClasses,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  factory SubjectAttendance.fromJson(Map<String, dynamic> json) {
    return SubjectAttendance(
      subjectId: json['subjectId'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? 'Unnamed Subject',
      courseCode: json['courseCode'] as String? ?? '',
      attendedClasses: (json['attendedClasses'] as num?)?.toInt() ?? 0,
      totalClasses: (json['totalClasses'] as num?)?.toInt() ?? 0,
      lastUpdated:
          DateTime.tryParse(json['lastUpdated'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subjectId': subjectId,
      'subjectName': subjectName,
      'courseCode': courseCode,
      'attendedClasses': attendedClasses,
      'totalClasses': totalClasses,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }
}
