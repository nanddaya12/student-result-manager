import '../models/user.dart';

class UserRepository {
  final List<User> _users = []; // In-memory storage for demo

  Future<User?> login(String email, String password, UserRole role) async {
    // Mock authentication - in real app, this would call an API
    final user = _users.firstWhere(
      (u) => u.email == email && u.role == role,
      orElse: () => User(
        id: '',
        email: '',
        name: '',
        role: role,
        studentId: '',
        teacherId: '',
        createdAt: DateTime.now(),
      ),
    );

    if (user.id.isEmpty) return null;

    return user;
  }

  Future<User?> signup({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    String? studentId,
    String? teacherId,
  }) async {
    // Check if user already exists
    final existingUser = _users.firstWhere(
      (u) => u.email == email,
      orElse: () => User(
        id: '',
        email: '',
        name: '',
        role: role,
        studentId: '',
        teacherId: '',
        createdAt: DateTime.now(),
      ),
    );

    if (existingUser.id.isNotEmpty) return null; // User already exists

    final user = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      name: name,
      role: role,
      studentId: studentId ?? '',
      teacherId: teacherId ?? '',
      createdAt: DateTime.now(),
    );

    _users.add(user);
    return user;
  }

  Future<List<User>> getAllUsers() async {
    return _users;
  }

  Future<User?> getUserById(String id) async {
    return _users.firstWhere((u) => u.id == id, orElse: () => null as User);
  }
}
