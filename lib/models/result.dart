class Result {
  final String id;
  final String studentId;
  final String courseCode;
  final String courseName;
  final String grade;
  final double gpa;
  final String semester;
  final int year;
  final DateTime createdAt;

  Result({
    required this.id,
    required this.studentId,
    required this.courseCode,
    required this.courseName,
    required this.grade,
    required this.gpa,
    required this.semester,
    required this.year,
    required this.createdAt,
  });

  factory Result.fromMap(Map<String, dynamic> m) => Result(
    id: m['id'] ?? '',
    studentId: m['studentId'] ?? '',
    courseCode: m['courseCode'] ?? '',
    courseName: m['courseName'] ?? '',
    grade: m['grade'] ?? '',
    gpa: (m['gpa'] ?? 0.0).toDouble(),
    semester: m['semester'] ?? '',
    year: m['year'] ?? 2024,
    createdAt: DateTime.parse(m['createdAt'] ?? DateTime.now().toIso8601String()),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'studentId': studentId,
    'courseCode': courseCode,
    'courseName': courseName,
    'grade': grade,
    'gpa': gpa,
    'semester': semester,
    'year': year,
    'createdAt': createdAt.toIso8601String(),
  };

  String get gradePointDisplay => '${grade} (${gpa.toStringAsFixed(2)})';

  static double gradeToGPA(String grade) {
    switch (grade.toUpperCase()) {
      case 'A+':
      case 'A':
        return 4.0;
      case 'A-':
        return 3.67;
      case 'B+':
        return 3.33;
      case 'B':
        return 3.0;
      case 'B-':
        return 2.67;
      case 'C+':
        return 2.33;
      case 'C':
        return 2.0;
      case 'C-':
        return 1.67;
      case 'D+':
        return 1.33;
      case 'D':
        return 1.0;
      case 'F':
        return 0.0;
      default:
        return 0.0;
    }
  }

  static String gpaToGrade(double gpa) {
    if (gpa >= 4.0) return 'A';
    if (gpa >= 3.67) return 'A-';
    if (gpa >= 3.33) return 'B+';
    if (gpa >= 3.0) return 'B';
    if (gpa >= 2.67) return 'B-';
    if (gpa >= 2.33) return 'C+';
    if (gpa >= 2.0) return 'C';
    if (gpa >= 1.67) return 'C-';
    if (gpa >= 1.33) return 'D+';
    if (gpa >= 1.0) return 'D';
    return 'F';
  }
}
