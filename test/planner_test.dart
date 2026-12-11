import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studentplanner/screens/holidays_screen.dart';
import 'package:studentplanner/models/task.dart';
import 'package:studentplanner/providers/task_provider.dart';

void main() {
  final day = Holiday(DateTime(2026, 1, 1), 'Жаңа жыл');
  test('holiday JSON round trip', () {
    expect(
      Holiday.fromJson(jsonDecode(jsonEncode(day.toJson()))).name,
      day.name,
    );
  });
  test('holiday date format', () => expect(day.toJson()['date'], '2026-01-01'));
  test(
    'malformed date rejected',
    () => expect(
      () => Holiday.fromJson({'date': 'oops', 'localName': 'X'}),
      throwsFormatException,
    ),
  );
  test(
    'missing name rejected',
    () => expect(
      () => Holiday.fromJson({'date': '2026-01-01'}),
      throwsA(isA<TypeError>()),
    ),
  );
  test('REST country, year, UTF-8 and order', () async {
    final client = MockClient((r) async {
      expect(r.url.path, '/api/v3/PublicHolidays/2026/KZ');
      return http.Response.bytes(
        utf8.encode(
          jsonEncode([
            {'date': '2026-03-21', 'localName': 'Наурыз'},
            day.toJson(),
          ]),
        ),
        200,
      );
    });
    expect((await loadHolidays(2026, client)).map((d) => d.name), [
      'Жаңа жыл',
      'Наурыз',
    ]);
  });
  test(
    'empty holiday response',
    () async => expect(
      await loadHolidays(
        2026,
        MockClient((_) async => http.Response('[]', 200)),
      ),
      isEmpty,
    ),
  );
  test(
    'REST server error',
    () => expect(
      loadHolidays(2026, MockClient((_) async => http.Response('', 503))),
      throwsStateError,
    ),
  );
  test(
    'REST malformed JSON',
    () => expect(
      loadHolidays(2026, MockClient((_) async => http.Response('!', 200))),
      throwsFormatException,
    ),
  );
  final t = Task(
    title: 'Есеп',
    deadline: DateTime(2026, 11, 28, 17),
    priority: Priority.high,
  );
  test(
    'SQLite model preserves deadline',
    () => expect(Task.fromMap(t.toMap()).deadline, t.deadline),
  );
  test(
    'SQLite model preserves priority',
    () => expect(Task.fromMap(t.toMap()).priority, Priority.high),
  );
  test(
    'completion preserves title',
    () => expect(t.copyWith(isDone: true).title, t.title),
  );
  test(
    'completed bit saved',
    () => expect(t.copyWith(isDone: true).toMap()['isDone'], 1),
  );
  test('empty plan progress', () => expect(TaskProvider().progress, 0));
}
