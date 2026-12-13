enum TimetableStatus {
  scheduled,
  rescheduled,
  cancelled,
  extraClass;

  static TimetableStatus fromApiString(String? value) {
    switch (value?.toLowerCase()) {
      case 'rescheduled':
        return TimetableStatus.rescheduled;
      case 'cancelled':
      case 'canceled':
        return TimetableStatus.cancelled;
      case 'extraclass':
      case 'extra_class':
        return TimetableStatus.extraClass;
      case 'scheduled':
      default:
        return TimetableStatus.scheduled;
    }
  }
}

class TimetableSlot {
  final String id;
  final String subjectId;
  final String subjectName;
  final String room;
  final String professorName;
  final DateTime startTime;
  final DateTime endTime;
  final TimetableStatus status;
  final String? changeNote;

  const TimetableSlot({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.room,
    required this.professorName,
    required this.startTime,
    required this.endTime,
    this.status = TimetableStatus.scheduled,
    this.changeNote,
  });

  bool get isCancelled => status == TimetableStatus.cancelled;

  TimetableSlot copyWith({
    String? id,
    String? subjectId,
    String? subjectName,
    String? room,
    String? professorName,
    DateTime? startTime,
    DateTime? endTime,
    TimetableStatus? status,
    String? changeNote,
  })
  {
    return TimetableSlot(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
      room: room ?? this.room,
      professorName: professorName ?? this.professorName,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      changeNote: changeNote ?? this.changeNote,
    );
  }

  factory TimetableSlot.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return TimetableSlot(
      id: json['id'] as String? ?? '',
      subjectId: json['subjectId'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? 'Class',
      room: json['room'] as String? ?? 'TBA',
      professorName: json['professorName'] as String? ?? 'Faculty',
      startTime: DateTime.tryParse(json['startTime'] as String? ?? '') ?? now,
      endTime:
          DateTime.tryParse(json['endTime'] as String? ?? '') ??
          now.add(const Duration(hours: 1)),
      status: TimetableStatus.fromApiString(json['status'] as String?),
      changeNote: json['changeNote'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectId': subjectId,
      'subjectName': subjectName,
      'room': room,
      'professorName': professorName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'status': status.name,
      'changeNote': changeNote,
    };
  }
    
}