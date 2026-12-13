enum UserRole {
  student,
  professor;

  static UserRole fromApiString(String? value) {
    switch (value?.toLowerCase()) {
      case 'student':
        return UserRole.student;
      case 'professor':
        return UserRole.professor;
      default:
        return UserRole.student;
    }
  }

  String toApiString() => name;
}
