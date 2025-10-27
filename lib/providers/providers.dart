import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/firestore_service.dart';
import '../repositories/announcement_repository.dart';
import '../repositories/assignment_repository.dart';
import '../repositories/result_repository.dart';
import '../repositories/user_repository.dart';
import '../models/announcement.dart';
import '../models/assignment.dart';
import '../models/result.dart';
import '../models/user.dart';
import 'package:uuid/uuid.dart';

final firestoreServiceProvider = Provider((ref) => FirestoreService());

final announcementRepoProvider = Provider((ref) {
  final svc = ref.watch(firestoreServiceProvider);
  return AnnouncementRepository(remote: svc);
});

final assignmentRepoProvider = Provider((ref) {
  final svc = ref.watch(firestoreServiceProvider);
  return AssignmentRepository(remote: svc);
});

final userRepoProvider = Provider((ref) => UserRepository());

final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, User?>((ref) {
  return CurrentUserNotifier();
});

class CurrentUserNotifier extends StateNotifier<User?> {
  CurrentUserNotifier() : super(null);

  void setUser(User user) {
    state = user;
  }

  void clearUser() {
    state = null;
  }
}

final resultRepoProvider = Provider((ref) {
  final svc = ref.watch(firestoreServiceProvider);
  return ResultRepository(remote: svc);
});

final announcementsProvider = FutureProvider<List<Announcement>>((ref) async {
  final repo = ref.watch(announcementRepoProvider);
  return repo.getAll();
});

final assignmentsProvider = FutureProvider<List<Assignment>>((ref) async {
  final repo = ref.watch(assignmentRepoProvider);
  return repo.getAll();
});



final resultsProvider = FutureProvider<List<Result>>((ref) async {
  final repo = ref.watch(resultRepoProvider);
  return repo.getAll();
});

final resultsByStudentProvider = FutureProvider.family<List<Result>, String>((ref, studentId) async {
  final repo = ref.watch(resultRepoProvider);
  return repo.getByStudentId(studentId);
});

final resultsBySemesterProvider = FutureProvider.family<List<Result>, Map<String, dynamic>>((ref, params) async {
  final repo = ref.watch(resultRepoProvider);
  final semester = params['semester'] as String;
  final year = params['year'] as int;
  return repo.getBySemester(semester, year);
});

final overallGPAProvider = FutureProvider.family<double, String>((ref, studentId) async {
  final repo = ref.watch(resultRepoProvider);
  return repo.getOverallGPA(studentId);
});

final createAnnouncementProvider = Provider((ref) {
  final repo = ref.watch(announcementRepoProvider);
  return (String title, String body) async {
    final a = Announcement(
      id: Uuid().v4(),
      title: title,
      body: body,
      createdAt: DateTime.now(),
    );
    await repo.add(a);
  };
});

final createAssignmentProvider = Provider((ref) {
  final repo = ref.watch(assignmentRepoProvider);
  return (String title, String course, DateTime dueDate) async {
    final a = Assignment(
      id: Uuid().v4(),
      title: title,
      course: course,
      dueDate: dueDate,
    );
    await repo.add(a);
  };
});

final updateAssignmentProvider = Provider((ref) {
  final repo = ref.watch(assignmentRepoProvider);
  return (Assignment assignment) async {
    await repo.update(assignment);
  };
});

final deleteAssignmentProvider = Provider((ref) {
  final repo = ref.watch(assignmentRepoProvider);
  return (String id) async {
    await repo.delete(id);
  };
});



final createResultProvider = Provider((ref) {
  final repo = ref.watch(resultRepoProvider);
  return (String studentId, String courseCode, String courseName, String grade, String semester, int year) async {
    final gpa = Result.gradeToGPA(grade);
    final result = Result(
      id: Uuid().v4(),
      studentId: studentId,
      courseCode: courseCode,
      courseName: courseName,
      grade: grade,
      gpa: gpa,
      semester: semester,
      year: year,
      createdAt: DateTime.now(),
    );
    await repo.add(result);
  };
});

final updateResultProvider = Provider((ref) {
  final repo = ref.watch(resultRepoProvider);
  return (Result result) async {
    await repo.update(result);
  };
});

final deleteResultProvider = Provider((ref) {
  final repo = ref.watch(resultRepoProvider);
  return (String id) async {
    await repo.delete(id);
  };
});
