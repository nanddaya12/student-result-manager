import 'package:hive/hive.dart';
import '../models/assignment.dart';
import '../data/firestore_service.dart';
import '../data/hive_service.dart';

class AssignmentRepository {
  final FirestoreService remote;
  AssignmentRepository({required this.remote});

  Future<List<Assignment>> getAll() async {
    // Read from Hive cache first
    final box = Hive.box(HiveService.assignmentsBox);
    final cached = box.values.map((e) => Assignment.fromMap(Map<String, dynamic>.from(e))).toList();
    if (cached.isNotEmpty) return cached;

    // Otherwise fetch remote and cache
    final remoteList = await remote.fetchAssignments();
    for (var a in remoteList) {
      box.put(a.id, a.toMap());
    }
    return remoteList;
  }

  Future<void> add(Assignment a) async {
    final box = Hive.box(HiveService.assignmentsBox);
    box.put(a.id, a.toMap());
    await remote.addAssignment(a);
  }

  Future<void> update(Assignment a) async {
    final box = Hive.box(HiveService.assignmentsBox);
    box.put(a.id, a.toMap());
    await remote.updateAssignment(a);
  }

  Future<void> delete(String id) async {
    final box = Hive.box(HiveService.assignmentsBox);
    box.delete(id);
    await remote.deleteAssignment(id);
  }
}
