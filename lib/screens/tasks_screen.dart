import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme.dart';
import 'add_task_screen.dart';
import 'subjects_screen.dart';

enum TaskFilter { all, today, active, done }

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  String _query = "";
  TaskFilter _filter = TaskFilter.all;

  static const _weekdays = [
    'Дүйсенбі',
    'Сейсенбі',
    'Сәрсенбі',
    'Бейсенбі',
    'Жұма',
    'Сенбі',
    'Жексенбі',
  ];
  static const _months = [
    'қаңтар',
    'ақпан',
    'наурыз',
    'сәуір',
    'мамыр',
    'маусым',
    'шілде',
    'тамыз',
    'қыркүйек',
    'қазан',
    'қараша',
    'желтоқсан',
  ];
  static const _filterLabels = {
    TaskFilter.all: 'Барлығы',
    TaskFilter.today: 'Бүгін',
    TaskFilter.active: 'Орындалмаған',
    TaskFilter.done: 'Орындалған',
  };

  String _dateLine() {
    final n = DateTime.now();
    return '${_weekdays[n.weekday - 1]}, ${n.day} ${_months[n.month - 1]}';
  }

  List<Task> _apply(List<Task> all) {
    final now = DateTime.now();
    List<Task> r;
    switch (_filter) {
      case TaskFilter.all:
        r = List.of(all);
        break;
      case TaskFilter.today:
        r = all
            .where(
              (t) =>
                  t.deadline.year == now.year &&
                  t.deadline.month == now.month &&
                  t.deadline.day == now.day,
            )
            .toList();
        break;
      case TaskFilter.active:
        r = all.where((t) => !t.isDone).toList();
        break;
      case TaskFilter.done:
        r = all.where((t) => t.isDone).toList();
        break;
    }
    r.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      return a.deadline.compareTo(b.deadline);
    });
    return r;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();
    final visible = _apply(p.tasks)
        .where(
          (t) =>
              t.title.toLowerCase().contains(_query) ||
              (p.subjectOf(t.subjectId)?.name.toLowerCase().contains(_query) ??
                  false),
        )
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          _Header(
            dateLine: _dateLine(),
            done: p.doneCount,
            total: p.tasks.length,
            progress: p.progress,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Тапсырма немесе пән іздеу',
              ),
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                for (final f in TaskFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_filterLabels[f]!),
                      selected: _filter == f,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _filter == f ? Colors.white : AppColors.ink,
                      ),
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.menu_book_rounded, size: 18),
                  label: const Text('Пәндер'),
                  backgroundColor: Colors.white,
                  side: BorderSide.none,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SubjectsScreen()),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const _EmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final t = visible[i];
                      return Dismissible(
                        key: ValueKey(t.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF5350),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.delete_rounded,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) => p.deleteTask(t.id!),
                        child: GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddTaskScreen(task: t),
                            ),
                          ),
                          child: _TaskCard(
                            task: t,
                            subject: p.subjectOf(t.subjectId),
                            onToggle: () => p.toggleDone(t),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTaskScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Жаңа тапсырма'),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.dateLine,
    required this.done,
    required this.total,
    required this.progress,
  });

  final String dateLine;
  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.of(context).padding.top + 20,
        24,
        28,
      ),
      decoration: const BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF302B68), Color(0xFF5D509E)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLine,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Сәлем, Студент 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  total == 0
                      ? 'Алғашқы тапсырмаңызды қосыңыз'
                      : '$done / $total тапсырма орындалды',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => SizedBox(
              width: 76,
              height: 76,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: v,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                  Center(
                    child: Text(
                      '${(v * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.subject,
    required this.onToggle,
  });

  final Task task;
  final Subject? subject;
  final VoidCallback onToggle;

  String _left(DateTime d) {
    final diff = d.difference(DateTime.now());
    if (diff.isNegative) return 'Мерзімі өтті';
    if (diff.inHours < 1) return '${diff.inMinutes} мин қалды';
    if (diff.inHours < 24) return '${diff.inHours} сағ қалды';
    return '${diff.inDays} күн қалды';
  }

  @override
  Widget build(BuildContext context) {
    final accent = Color(subject?.color ?? 0xFF6C4DFF);
    final overdue = !task.isDone && task.deadline.isBefore(DateTime.now());
    final urgent =
        !task.isDone &&
        !overdue &&
        task.deadline.difference(DateTime.now()).inHours < 24;
    final timeColor = overdue
        ? const Color(0xFFEF5350)
        : urgent
        ? const Color(0xFFFFA726)
        : AppColors.muted;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(width: 6, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: onToggle,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: task.isDone ? headerGradient : null,
                            shape: BoxShape.circle,
                            border: task.isDone
                                ? null
                                : Border.all(color: AppColors.muted, width: 2),
                          ),
                          child: task.isDone
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: task.isDone
                                    ? AppColors.muted
                                    : AppColors.ink,
                                decoration: task.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      subject?.name ?? 'Пәнсіз',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 14,
                                  color: timeColor,
                                ),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    task.isDone
                                        ? 'Орындалды'
                                        : _left(task.deadline),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: timeColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.flag_rounded,
                        color: priorityColor(task.priority),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome_rounded, size: 56, color: AppColors.primary),
          SizedBox(height: 12),
          Text(
            'Мұнда әзірше ештеңе жоқ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Жаңа тапсырма қосып көріңіз',
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
