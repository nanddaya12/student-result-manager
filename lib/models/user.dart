enum UserRole { student, teacher }

class User {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final String studentId; // For students
  final String teacherId; // For teachers
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.studentId,
    required this.teacherId,
    required this.createdAt,
  });

  factory User.fromMap(Map<String, dynamic> m) => User(
    id: m['id'] ?? '',
    email: m['email'] ?? '',
    name: m['name'] ?? '',
    role: UserRole.values[m['role'] ?? 0],
    studentId: m['studentId'] ?? '',
    teacherId: m['teacherId'] ?? '',
    createdAt: DateTime.parse(m['createdAt'] ?? DateTime.now().toIso8601String()),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'email': email,
    'name': name,
    'role': role.index,
    'studentId': studentId,
    'teacherId': teacherId,
    'createdAt': createdAt.toIso8601String(),
  };

  bool get isStudent => role == UserRole.student;
  bool get isTeacher => role == UserRole.teacher;
}
