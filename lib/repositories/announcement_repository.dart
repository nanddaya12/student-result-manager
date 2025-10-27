import 'package:hive/hive.dart';
import '../models/announcement.dart';
import '../data/firestore_service.dart';
import '../data/hive_service.dart';
import 'dart:async';

class AnnouncementRepository {
  final FirestoreService remote;
  AnnouncementRepository({required this.remote});

  Future<List<Announcement>> getAll() async {
    // Read from Hive cache first
    final box = Hive.box(HiveService.announcementsBox);
    final cached = box.values.map((e) => Announcement.fromMap(Map<String, dynamic>.from(e))).toList();
    if (cached.isNotEmpty) return cached;

    // Otherwise fetch remote and cache
    final remoteList = await remote.fetchAnnouncements();
    for (var a in remoteList) {
      box.put(a.id, a.toMap());
    }
    return remoteList;
  }

  Future<void> add(Announcement a) async {
    final box = Hive.box(HiveService.announcementsBox);
    box.put(a.id, a.toMap());
    await remote.addAnnouncement(a);
  }
}
