import 'package:hive/hive.dart';
import '../models/timetable.dart';
import '../data/firestore_service.dart';
import '../data/hive_service.dart';

class TimetableRepository {
  final FirestoreService remote;
  TimetableRepository({required this.remote});

  Future<List<TimetableSlot>> getAll() async {
    // Read from Hive cache first
    final box = Hive.box(HiveService.timetableBox);
    final cached = box.values.map((e) => TimetableSlot.fromMap(Map<String, dynamic>.from(e))).toList();
    if (cached.isNotEmpty) return cached;

    // Otherwise fetch remote and cache
    final remoteList = await remote.fetchTimetable();
    for (var slot in remoteList) {
      box.put(slot.id, slot.toMap());
    }
    return remoteList;
  }

  Future<List<TimetableSlot>> getByDepartmentAndYear(Department department, Year year) async {
    final allSlots = await getAll();
    return allSlots.where((slot) => slot.department == department && slot.year == year).toList();
  }

  Future<void> add(TimetableSlot slot) async {
    final box = Hive.box(HiveService.timetableBox);
    box.put(slot.id, slot.toMap());
    await remote.addTimetableSlot(slot);
  }

  Future<void> update(TimetableSlot slot) async {
    final box = Hive.box(HiveService.timetableBox);
    box.put(slot.id, slot.toMap());
    await remote.updateTimetableSlot(slot);
  }

  Future<void> delete(String id) async {
    final box = Hive.box(HiveService.timetableBox);
    box.delete(id);
    await remote.deleteTimetableSlot(id);
  }

  Future<void> clearAll() async {
    final box = Hive.box(HiveService.timetableBox);
    await box.clear();
  }
}
