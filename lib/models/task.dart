enum Priority { low, medium, high }

class Task {
  final int? id;
  final int? subjectId;
  final String title;
  final String description;
  final DateTime deadline;
  final Priority priority;
  final bool isDone;

  Task({
    this.id,
    this.subjectId,
    required this.title,
    this.description = '',
    required this.deadline,
    this.priority = Priority.medium,
    this.isDone = false,
  });

  Task copyWith({
    int? id,
    int? subjectId,
    String? title,
    String? description,
    DateTime? deadline,
    Priority? priority,
    bool? isDone,
  }) =>
      Task(
        id: id ?? this.id,
        subjectId: subjectId ?? this.subjectId,
        title: title ?? this.title,
        description: description ?? this.description,
        deadline: deadline ?? this.deadline,
        priority: priority ?? this.priority,
        isDone: isDone ?? this.isDone,
      );

  Map<String, dynamic> toMap() => {
    'id': id,
    'subjectId': subjectId,
    'title': title,
    'description': description,
    'deadline': deadline.millisecondsSinceEpoch,
    'priority': priority.index,
    'isDone': isDone ? 1 : 0,
  };

  factory Task.fromMap(Map<String, dynamic> m) => Task(
    id: m['id'] as int?,
    subjectId: m['subjectId'] as int?,
    title: m['title'] as String,
    description: (m['description'] ?? '') as String,
    deadline: DateTime.fromMillisecondsSinceEpoch(m['deadline'] as int),
    priority: Priority.values[m['priority'] as int],
    isDone: (m['isDone'] as int) == 1,
  );
}