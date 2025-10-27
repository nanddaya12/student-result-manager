import 'package:flutter/material.dart';

enum Department {
  computerSystems,
  softwareEngineering,
  electricalEngineering,
  mechanicalEngineering,
  civilEngineering,
  chemicalEngineering,
  biomedicalEngineering,
  telecommunication,
}

enum Year {
  first,
  second,
  third,
  fourth,
}

class TimetableSlot {
  final String id;
  final String courseName;
  final String courseCode;
  final String instructor;
  final String room;
  final Department department;
  final Year year;
  final int dayOfWeek; // 1 = Monday, 7 = Sunday
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String color; // Hex color code

  TimetableSlot({
    required this.id,
    required this.courseName,
    required this.courseCode,
    required this.instructor,
    required this.room,
    required this.department,
    required this.year,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.color,
  });

  factory TimetableSlot.fromMap(Map<String, dynamic> m) => TimetableSlot(
    id: m['id'] ?? '',
    courseName: m['courseName'] ?? '',
    courseCode: m['courseCode'] ?? '',
    instructor: m['instructor'] ?? '',
    room: m['room'] ?? '',
    department: Department.values[m['department'] ?? 0],
    year: Year.values[m['year'] ?? 0],
    dayOfWeek: m['dayOfWeek'] ?? 1,
    startTime: TimeOfDay(
      hour: m['startHour'] ?? 9,
      minute: m['startMinute'] ?? 0,
    ),
    endTime: TimeOfDay(
      hour: m['endHour'] ?? 10,
      minute: m['endMinute'] ?? 0,
    ),
    color: m['color'] ?? '#6366F1',
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'courseName': courseName,
    'courseCode': courseCode,
    'instructor': instructor,
    'room': room,
    'department': department.index,
    'year': year.index,
    'dayOfWeek': dayOfWeek,
    'startHour': startTime.hour,
    'startMinute': startTime.minute,
    'endHour': endTime.hour,
    'endMinute': endTime.minute,
    'color': color,
  };

  String get dayName {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[dayOfWeek - 1];
  }

  String get departmentName {
    switch (department) {
      case Department.computerSystems:
        return 'Computer Systems';
      case Department.softwareEngineering:
        return 'Software Engineering';
      case Department.electricalEngineering:
        return 'Electrical Engineering';
      case Department.mechanicalEngineering:
        return 'Mechanical Engineering';
      case Department.civilEngineering:
        return 'Civil Engineering';
      case Department.chemicalEngineering:
        return 'Chemical Engineering';
      case Department.biomedicalEngineering:
        return 'Biomedical Engineering';
      case Department.telecommunication:
        return 'Telecommunication';
    }
  }

  String get yearName {
    switch (year) {
      case Year.first:
        return '1st Year';
      case Year.second:
        return '2nd Year';
      case Year.third:
        return '3rd Year';
      case Year.fourth:
        return '4th Year';
    }
  }

  String get timeRange => '${startTime.formatString()} - ${endTime.formatString()}';

  Duration get duration => Duration(
    hours: endTime.hour - startTime.hour,
    minutes: endTime.minute - startTime.minute,
  );
}

extension TimeOfDayExtension on TimeOfDay {
  String formatString() {
    final hour = this.hour > 12 ? this.hour - 12 : (this.hour == 0 ? 12 : this.hour);
    final period = this.hour >= 12 ? 'PM' : 'AM';
    final minute = this.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  int toMinutes() => hour * 60 + minute;

  static TimeOfDay fromMinutes(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    return TimeOfDay(hour: hour, minute: minute);
  }
}
