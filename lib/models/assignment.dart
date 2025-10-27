class Assignment {
  final String id;
  final String title;
  final String course;
  final DateTime dueDate;
  final bool completed;

  Assignment({
    required this.id,
    required this.title,
    required this.course,
    required this.dueDate,
    this.completed = false,
  });

  factory Assignment.fromMap(Map<String, dynamic> m) => Assignment(
    id: m['id'] ?? '',
    title: m['title'] ?? '',
    course: m['course'] ?? '',
    dueDate: DateTime.parse(m['dueDate'] ?? DateTime.now().toIso8601String()),
    completed: m['completed'] ?? false,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'course': course,
    'dueDate': dueDate.toIso8601String(),
    'completed': completed,
  };
}
