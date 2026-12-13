import 'user_role.dart';

class UserProfile {
  final String id;
  final String fullName;
  final int age;
  final String rollOrFacultyId;
  final String gender;
  final String department;
  final UserRole role;
  final String? avatarPath;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.age,
    required this.rollOrFacultyId,
    required this.gender,
    required this.department,
    required this.role,
    this.avatarPath,
  });

  UserProfile copyWith({
    String? id,
    String? fullName,
    int? age,
    String? rollOrFacultyId,
    String? gender,
    String? department,
    UserRole? role,
    String? avatarPath,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      rollOrFacultyId: rollOrFacultyId ?? this.rollOrFacultyId,
      gender: gender ?? this.gender,
      department: department ?? this.department,
      role: role ?? this.role,
      avatarPath: avatarPath ?? this.avatarPath,
    );
  }
}
