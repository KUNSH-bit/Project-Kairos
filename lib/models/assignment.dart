class Assignment {
  final String id;
  final String subjectId;
  final String subjectName;
  final String title;
  final String description;
  final DateTime dueDate;
  final bool isCompletedLocally;

  const Assignment({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.title,
    required this.description,
    required this.dueDate,
    this.isCompletedLocally = false,
  });

  bool get isOverdue => !isCompletedLocally && DateTime.now().isAfter(dueDate);

  Assignment copyWith({
    String? id,
    String? subjectId,
    String? subjectName,
    String? title,
    String? description,
    DateTime? dueDate,
    bool? isCompletedLocally,
  }) {
    return Assignment(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      subjectName: subjectName ?? this.subjectName,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      isCompletedLocally: isCompletedLocally ?? this.isCompletedLocally,
    );
  }

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] as String? ?? '',
      subjectId: json['subjectId'] as String? ?? '',
      subjectName: json['subjectName'] as String? ?? 'General',
      title: json['title'] as String? ?? 'Untitled Assignment',
      description: json['description'] as String? ?? '',
      dueDate:
          DateTime.tryParse(json['dueDate'] as String? ?? '') ?? DateTime.now(),
      isCompletedLocally: json['isCompletedLocally'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectId': subjectId,
      'subjectName': subjectName,
      'title': title,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'isCompletedLocally': isCompletedLocally,
    };
  }
}
