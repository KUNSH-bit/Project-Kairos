class Announcement {
  final String id;
  final String title;
  final String body;
  final String authorName;
  final String? subjectName;
  final DateTime postedAt;
  final bool isUrgent;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.authorName,
    this.subjectName,
    required this.postedAt,
    this.isUrgent = false,
  });

  Announcement copyWith({
    String? id,
    String? title,
    String? body,
    String? authorName,
    String? subjectName,
    DateTime? postedAt,
    bool? isUrgent,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      authorName: authorName ?? this.authorName,
      subjectName: subjectName ?? this.subjectName,
      postedAt: postedAt ?? this.postedAt,
      isUrgent: isUrgent ?? this.isUrgent,
    );
  }

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Notice',
      body: json['body'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Administration',
      subjectName: json['subjectName'] as String?,
      postedAt:
          DateTime.tryParse(json['postedAt'] as String? ?? '') ??
          DateTime.now(),
      isUrgent: json['isUrgent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'authorName': authorName,
      'subjectName': subjectName,
      'postedAt': postedAt.toIso8601String(),
      'isUrgent': isUrgent,
    };
  }
}
