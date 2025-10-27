import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

class HiveService {
  static const String announcementsBox = 'announcements_box';
  static const String assignmentsBox = 'assignments_box';
  static const String timetableBox = 'timetable_box';
  static const String resultsBox = 'results_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(announcementsBox);
    await Hive.openBox(assignmentsBox);
    await Hive.openBox(timetableBox);
    await Hive.openBox(resultsBox);
  }
}
