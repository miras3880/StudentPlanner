import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../theme.dart';
import 'add_task_screen.dart';

class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key});

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> {
  static const _weekdays = [
    'Дүйсенбі',
    'Сейсенбі',
    'Сәрсенбі',
    'Бейсенбі',
    'Жұма',
    'Сенбі',
    'Жексенбі',
  ];

  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<TaskProvider>();
    final now = DateTime.now();
    final monday = DateTime(
      now.year,
      now.month,
      now.day - now.weekday + 1 + _offset * 7,
    );
    final days = List.generate(
      8,
      (index) => DateTime(monday.year, monday.month, monday.day + index),
    );
    final date = DateFormat('dd.MM.yyyy');
    final time = DateFormat('HH:mm');
    final tasks = planner.tasks
        .where(
          (task) =>
              !task.deadline.isBefore(monday) &&
              task.deadline.isBefore(days.last),
        )
        .toList();
    final done = tasks.where((task) => task.isDone).length;

    return CustomScrollView(
      key: const PageStorageKey('week'),
      slivers: [
        SliverAppBar(
          pinned: true,
          backgroundColor: Color(PlannerPalette.week.tint),
          title: const Text('Апталық жоспар'),
          actions: [
            IconButton(
              tooltip: 'Осы апта',
              onPressed: _offset == 0
                  ? null
                  : () => setState(() => _offset = 0),
              icon: const Icon(Icons.today_outlined),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverList.list(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Алдыңғы апта',
                            onPressed: () => setState(() => _offset--),
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: Text(
                              '${date.format(monday)} – ${date.format(days[6])}',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Келесі апта',
                            onPressed: () => setState(() => _offset++),
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      Text('Орындалған тапсырмалар: $done / ${tasks.length}'),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: LinearProgressIndicator(
                          value: tasks.isEmpty ? 0 : done / tasks.length,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              for (var index = 0; index < 7; index++)
                Card(
                  color: DateUtils.isSameDay(days[index], now)
                      ? Theme.of(context).colorScheme.primaryContainer
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ListTile(
                          title: Text(
                            _weekdays[index],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          trailing: Text(
                            DateFormat('dd.MM').format(days[index]),
                          ),
                        ),
                        for (final lesson in planner.scheduleOf(index + 1))
                          ListTile(
                            dense: true,
                            leading: const Icon(Icons.school_outlined),
                            title: Text(lesson.subjectName ?? 'Сабақ'),
                            subtitle: Text(
                              '${lesson.startTime}–${lesson.endTime}'
                              '${lesson.room?.isNotEmpty == true ? ' · ${lesson.room}' : ''}',
                            ),
                          ),
                        for (final task in tasks.where(
                          (task) =>
                              DateUtils.isSameDay(task.deadline, days[index]),
                        ))
                          ListTile(
                            dense: true,
                            leading: Icon(
                              task.isDone
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: task.isDone
                                  ? null
                                  : priorityColor(task.priority),
                            ),
                            title: Text(task.title),
                            subtitle: Text(
                              '${time.format(task.deadline)} · ${priorityLabel(task.priority)}'
                              ' · ${task.isDone ? 'Орындалды' : 'Орындалмаған'}',
                            ),
                            onTap: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddTaskScreen(task: task),
                              ),
                            ),
                          ),
                        if (planner.scheduleOf(index + 1).isEmpty &&
                            !tasks.any(
                              (task) => DateUtils.isSameDay(
                                task.deadline,
                                days[index],
                              ),
                            ))
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: Text('Сабақ пен тапсырма жоқ'),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
