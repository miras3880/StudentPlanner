import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/schedule_item.dart';
import '../models/subject.dart';
import '../models/task.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'planner_v2.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE subjects(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            teacher TEXT,
            room TEXT,
            color INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE schedule(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subjectId INTEGER NOT NULL,
            dayOfWeek INTEGER NOT NULL,
            startTime TEXT NOT NULL,
            endTime TEXT NOT NULL,
            FOREIGN KEY(subjectId) REFERENCES subjects(id) ON DELETE CASCADE
          )''');
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subjectId INTEGER,
            title TEXT NOT NULL,
            description TEXT,
            deadline INTEGER NOT NULL,
            priority INTEGER NOT NULL,
            isDone INTEGER NOT NULL DEFAULT 0,
            FOREIGN KEY(subjectId) REFERENCES subjects(id) ON DELETE SET NULL
          )''');
      },
    );
  }

  // ---------- SUBJECTS ----------
  Future<int> insertSubject(Subject s) async =>
      (await database).insert('subjects', s.toMap()..remove('id'));

  Future<List<Subject>> getSubjects() async {
    final rows = await (await database).query('subjects', orderBy: 'name');
    return rows.map(Subject.fromMap).toList();
  }

  Future<int> updateSubject(Subject s) async => (await database)
      .update('subjects', s.toMap(), where: 'id = ?', whereArgs: [s.id]);

  Future<int> deleteSubject(int id) async =>
      (await database).delete('subjects', where: 'id = ?', whereArgs: [id]);

  // ---------- SCHEDULE ----------
  Future<int> insertScheduleItem(ScheduleItem i) async =>
      (await database).insert('schedule', i.toMap()..remove('id'));

  Future<List<ScheduleItem>> getScheduleByDay(int day) async {
    final rows = await (await database).rawQuery('''
      SELECT sc.*, s.name AS subjectName, s.room AS room, s.color AS color
      FROM schedule sc
      JOIN subjects s ON s.id = sc.subjectId
      WHERE sc.dayOfWeek = ?
      ORDER BY sc.startTime
    ''', [day]);
    return rows.map(ScheduleItem.fromMap).toList();
  }

  Future<int> deleteScheduleItem(int id) async =>
      (await database).delete('schedule', where: 'id = ?', whereArgs: [id]);

  // ---------- TASKS ----------
  Future<int> insertTask(Task t) async =>
      (await database).insert('tasks', t.toMap()..remove('id'));

  Future<List<Task>> getTasks() async {
    final rows = await (await database).query('tasks', orderBy: 'deadline');
    return rows.map(Task.fromMap).toList();
  }

  Future<int> updateTask(Task t) async => (await database)
      .update('tasks', t.toMap(), where: 'id = ?', whereArgs: [t.id]);

  Future<int> deleteTask(int id) async =>
      (await database).delete('tasks', where: 'id = ?', whereArgs: [id]);
}