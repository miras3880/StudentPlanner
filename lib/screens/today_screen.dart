import 'cloud_screen.dart';
import 'holidays_screen.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import 'add_task_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final planner = context.watch<TaskProvider>();
    final now = DateTime.now();
    final clock = DateFormat('HH:mm').format(now);
    final next = planner
        .scheduleOf(now.weekday)
        .where((lesson) => lesson.startTime.compareTo(clock) >= 0)
        .firstOrNull;
    final today = <Task>[];
    final overdue = <Task>[];
    for (final task in planner.tasks) {
      if (task.isDone) continue;
      if (task.deadline.isBefore(now)) {
        overdue.add(task);
      } else if (DateUtils.isSameDay(task.deadline, now)) {
        today.add(task);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүгін'),
        actions: [
          IconButton(
            tooltip: 'Қазақстан мерекелері',
            icon: const Icon(Icons.event_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HolidaysScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Бұлттағы мақсаттар',
            icon: const Icon(Icons.cloud_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CloudScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            DateFormat('dd.MM.yyyy').format(now),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.school_outlined),
              title: const Text('Келесі сабақ'),
              subtitle: Text(
                next == null
                    ? 'Бүгін алда сабақ жоқ'
                    : [
                        next.subjectName ?? 'Сабақ',
                        '${next.startTime}–${next.endTime}',
                        if (next.room?.isNotEmpty == true)
                          'Аудитория: ${next.room}',
                      ].join(' · '),
              ),
            ),
          ),
          _TaskSection(
            title: 'Бүгін тапсыру керек',
            tasks: today,
            empty: 'Бүгінге қалған тапсырма жоқ',
          ),
          _TaskSection(
            title: 'Мерзімі өткен',
            tasks: overdue,
            empty: 'Кешіккен тапсырма жоқ',
          ),
        ],
      ),
    );
  }
}

class _TaskSection extends StatelessWidget {
  const _TaskSection({
    required this.title,
    required this.tasks,
    required this.empty,
  });
  final String title;
  final List<Task> tasks;
  final String empty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (tasks.isEmpty)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(empty)),
        for (final task in tasks)
          Card(
            child: ListTile(
              title: Text(task.title),
              subtitle: Text(
                DateFormat('dd.MM.yyyy · HH:mm').format(task.deadline),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => AddTaskScreen(task: task)),
              ),
            ),
          ),
      ],
    );
  }
}
