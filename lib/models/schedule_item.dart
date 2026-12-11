class ScheduleItem {
  final int? id;
  final int subjectId;
  final int dayOfWeek; // 1 = дүйсенбі ... 7 = жексенбі
  final String startTime; // "09:00"
  final String endTime; // "10:30"

  // Базада сақталмайды, JOIN арқылы келеді
  final String? subjectName;
  final String? room;
  final int? color;

  ScheduleItem({
    this.id,
    required this.subjectId,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.subjectName,
    this.room,
    this.color,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'subjectId': subjectId,
    'dayOfWeek': dayOfWeek,
    'startTime': startTime,
    'endTime': endTime,
  };

  factory ScheduleItem.fromMap(Map<String, dynamic> m) => ScheduleItem(
    id: m['id'] as int?,
    subjectId: m['subjectId'] as int,
    dayOfWeek: m['dayOfWeek'] as int,
    startTime: m['startTime'] as String,
    endTime: m['endTime'] as String,
    subjectName: m['subjectName'] as String?,
    room: m['room'] as String?,
    color: m['color'] as int?,
  );
}