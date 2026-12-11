import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:studentplanner/main.dart';
import 'package:studentplanner/models/schedule_item.dart';
import 'package:studentplanner/models/task.dart';
import 'package:studentplanner/providers/task_provider.dart';

class _TestPlanner extends TaskProvider {
  @override
  final tasks = [
    Task(title: 'Аптаның тапсырмасы', deadline: DateTime.now(), isDone: true),
  ];

  @override
  List<ScheduleItem> scheduleOf(int day) => day == DateTime.now().weekday
      ? [
          ScheduleItem(
            subjectId: 1,
            dayOfWeek: day,
            startTime: '09:00',
            endTime: '10:00',
            subjectName: 'Математика',
          ),
        ]
      : [];
}

void main() {
  testWidgets('Weekly plan changes weeks and keeps recurring lessons', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<TaskProvider>(
        create: (_) => _TestPlanner(),
        child: const StudentPlannerApp(),
      ),
    );

    await tester.tap(find.byIcon(Icons.view_week_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Апталық жоспар'), findsOneWidget);
    expect(find.text('Орындалған тапсырмалар: 1 / 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Келесі апта'));
    await tester.pumpAndSettle();
    expect(find.text('Орындалған тапсырмалар: 0 / 0'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Математика'),
      250,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await Scrollable.ensureVisible(tester.element(find.text('Математика')), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(find.text('Математика').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Осы апта'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Аптаның тапсырмасы'),
      250,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await Scrollable.ensureVisible(tester.element(find.text('Аптаның тапсырмасы')), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(find.text('Аптаның тапсырмасы').hitTestable(), findsOneWidget);
  });
}
