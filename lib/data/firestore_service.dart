// Mock Firestore service for scaffold.
// Replace this with real Firebase logic when you enable Firebase for the project.
import 'dart:async';
import '../models/announcement.dart';
import '../models/assignment.dart';
import '../models/timetable.dart';
import '../models/result.dart';

class FirestoreService {
  // In-memory mock stores
  final List<Announcement> _announcements = [];
  final List<Assignment> _assignments = [];
  final List<TimetableSlot> _timetable = [];
  final List<Result> _results = [];

  Future<List<Announcement>> fetchAnnouncements() async {
    await Future.delayed(Duration(milliseconds: 200));
    return List.from(_announcements);
  }

  Future<List<Assignment>> fetchAssignments() async {
    await Future.delayed(Duration(milliseconds: 200));
    return List.from(_assignments);
  }

  Future<List<TimetableSlot>> fetchTimetable() async {
    await Future.delayed(Duration(milliseconds: 200));
    return List.from(_timetable);
  }

  Future<List<Result>> fetchResults() async {
    await Future.delayed(Duration(milliseconds: 200));
    return List.from(_results);
  }

  Future<void> addAnnouncement(Announcement a) async {
    _announcements.add(a);
  }

  Future<void> addAssignment(Assignment a) async {
    _assignments.add(a);
  }

  Future<void> addTimetableSlot(TimetableSlot slot) async {
    _timetable.add(slot);
  }

  Future<void> addResult(Result result) async {
    _results.add(result);
  }

  Future<void> updateAssignment(Assignment a) async {
    final index = _assignments.indexWhere((element) => element.id == a.id);
    if (index != -1) {
      _assignments[index] = a;
    }
  }

  Future<void> updateTimetableSlot(TimetableSlot slot) async {
    final index = _timetable.indexWhere((element) => element.id == slot.id);
    if (index != -1) {
      _timetable[index] = slot;
    }
  }

  Future<void> updateResult(Result result) async {
    final index = _results.indexWhere((element) => element.id == result.id);
    if (index != -1) {
      _results[index] = result;
    }
  }

  Future<void> deleteAssignment(String id) async {
    _assignments.removeWhere((element) => element.id == id);
  }

  Future<void> deleteTimetableSlot(String id) async {
    _timetable.removeWhere((element) => element.id == id);
  }

  Future<void> deleteResult(String id) async {
    _results.removeWhere((element) => element.id == id);
  }
}
