enum UserRole {
  student,
  admin,
  professor;

  static UserRole fromApiString(String? value) {
    switch (value?.toLowerCase()) {
      case 'student':
        return UserRole.student;
      case 'professor':
        return UserRole.professor;
      case 'admin':
      case 'administrator':
        return UserRole.admin;
      default:
        return UserRole.student;
    }
  }

  String toApiString() => name;
}
