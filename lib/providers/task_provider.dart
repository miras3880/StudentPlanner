import 'package:flutter/foundation.dart';

import '../database/db_helper.dart';
import '../models/schedule_item.dart';
import '../models/subject.dart';
import '../models/task.dart';
import '../services/notification_service.dart';

class TaskProvider extends ChangeNotifier {
  final _db = DbHelper.instance;

  List<Task> _tasks = [];
  List<Subject> _subjects = [];
  final Map<int, List<ScheduleItem>> _schedule = {};

  List<Task> get tasks => _tasks;
  List<Subject> get subjects => _subjects;
  List<ScheduleItem> scheduleOf(int day) => _schedule[day] ?? [];

  int get doneCount => _tasks.where((t) => t.isDone).length;
  double get progress => _tasks.isEmpty ? 0 : doneCount / _tasks.length;

  Future<void> load() async {
    _tasks = await _db.getTasks();
    _subjects = await _db.getSubjects();
    for (var d = 1; d <= 7; d++) {
      _schedule[d] = await _db.getScheduleByDay(d);
    }
    notifyListeners();
  }

  Subject? subjectOf(int? id) {
    if (id == null) return null;
    for (final s in _subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  // ---------- TASKS ----------
  Future<void> addTask(Task t) async {
    final id = await _db.insertTask(t);
    await NotificationService.scheduleForTask(t.copyWith(id: id));
    await load();
  }

  Future<void> updateTask(Task t) async {
    await _db.updateTask(t);
    await NotificationService.scheduleForTask(t);
    await load();
  }

  Future<void> toggleDone(Task t) async {
    final updated = t.copyWith(isDone: !t.isDone);
    await _db.updateTask(updated);
    await NotificationService.scheduleForTask(updated);
    await load();
  }

  Future<void> deleteTask(int id) async {
    await _db.deleteTask(id);
    await NotificationService.cancelForTask(id);
    await load();
  }

  // ---------- SUBJECTS ----------
  Future<int> addSubject(Subject s) async {
    final id = await _db.insertSubject(s);
    await load();
    return id;
  }

  Future<void> updateSubject(Subject s) async {
    await _db.updateSubject(s);
    await load();
  }

  Future<void> deleteSubject(int id) async {
    await _db.deleteSubject(id);
    await load();
  }

  // ---------- SCHEDULE ----------
  Future<void> addScheduleItem(ScheduleItem i) async {
    await _db.insertScheduleItem(i);
    await load();
  }

  Future<void> deleteScheduleItem(int id) async {
    await _db.deleteScheduleItem(id);
    await load();
  }
}