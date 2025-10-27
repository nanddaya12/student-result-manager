import 'package:hive/hive.dart';
import '../models/result.dart';
import '../data/firestore_service.dart';
import '../data/hive_service.dart';

class ResultRepository {
  final FirestoreService remote;
  ResultRepository({required this.remote});

  Future<List<Result>> getAll() async {
    // Read from Hive cache first
    final box = Hive.box(HiveService.resultsBox);
    final cached = box.values.map((e) => Result.fromMap(Map<String, dynamic>.from(e))).toList();
    if (cached.isNotEmpty) return cached;

    // Otherwise fetch remote and cache
    final remoteList = await remote.fetchResults();
    for (var result in remoteList) {
      box.put(result.id, result.toMap());
    }
    return remoteList;
  }

  Future<List<Result>> getByStudentId(String studentId) async {
    final allResults = await getAll();
    return allResults.where((result) => result.studentId == studentId).toList();
  }

  Future<List<Result>> getBySemester(String semester, int year) async {
    final allResults = await getAll();
    return allResults.where((result) => result.semester == semester && result.year == year).toList();
  }

  Future<double> getOverallGPA(String studentId) async {
    final results = await getByStudentId(studentId);
    if (results.isEmpty) return 0.0;

    double totalPoints = 0.0;
    int totalCredits = 0;

    // Assuming each course is 3 credits for simplicity
    const int creditsPerCourse = 3;
    for (var result in results) {
      totalPoints += result.gpa * creditsPerCourse;
      totalCredits += creditsPerCourse;
    }

    return totalCredits > 0 ? totalPoints / totalCredits : 0.0;
  }

  Future<void> add(Result result) async {
    final box = Hive.box(HiveService.resultsBox);
    box.put(result.id, result.toMap());
    await remote.addResult(result);
  }

  Future<void> update(Result result) async {
    final box = Hive.box(HiveService.resultsBox);
    box.put(result.id, result.toMap());
    await remote.updateResult(result);
  }

  Future<void> delete(String id) async {
    final box = Hive.box(HiveService.resultsBox);
    box.delete(id);
    await remote.deleteResult(id);
  }
}
