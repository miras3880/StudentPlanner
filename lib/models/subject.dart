class Subject {
  final int? id;
  final String name;
  final String teacher;
  final String room;
  final int color; // Color(value) түрінде сақталады

  Subject({
    this.id,
    required this.name,
    this.teacher = '',
    this.room = '',
    this.color = 0xFF7C4DFF,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'teacher': teacher,
    'room': room,
    'color': color,
  };

  factory Subject.fromMap(Map<String, dynamic> m) => Subject(
    id: m['id'] as int?,
    name: m['name'] as String,
    teacher: (m['teacher'] ?? '') as String,
    room: (m['room'] ?? '') as String,
    color: m['color'] as int,
  );
}