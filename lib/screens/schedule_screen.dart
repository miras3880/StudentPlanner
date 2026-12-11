import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/schedule_item.dart';
import '../providers/task_provider.dart';
import '../theme.dart';
import '../widgets/add_subject_dialog.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const _short = ['Дс', 'Сс', 'Ср', 'Бс', 'Жм', 'Сб', 'Жс'];
  static const _full = [
    'Дүйсенбі',
    'Сейсенбі',
    'Сәрсенбі',
    'Бейсенбі',
    'Жұма',
    'Сенбі',
    'Жексенбі',
  ];

  int _day = DateTime.now().weekday;

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _addLesson() async {
    int? subjectId;
    var saving = false;
    String? error;
    TimeOfDay start = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 10, minute: 30);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final subjects = ctx.watch<TaskProvider>().subjects;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Сабақ қосу • ${_full[_day - 1]}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in subjects)
                      InputChip(
                        label: Text(s.name),
                        selected: subjectId == s.id,
                        showCheckmark: false,
                        selectedColor: Color(s.color),
                        backgroundColor: Colors.white,
                        side: BorderSide.none,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: subjectId == s.id
                              ? Colors.white
                              : AppColors.ink,
                        ),
                        deleteIcon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: subjectId == s.id
                              ? Colors.white
                              : AppColors.muted,
                        ),
                        onSelected: (_) => setS(() => subjectId = s.id),
                        onDeleted: () async {
                          final deleted = await confirmDeleteSubject(ctx, s);
                          if (ctx.mounted && deleted && subjectId == s.id) {
                            setS(() => subjectId = null);
                          }
                        },
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Жаңа пән'),
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                      onPressed: () async {
                        final id = await showAddSubjectDialog(ctx);
                        if (ctx.mounted && id != null) {
                          setS(() => subjectId = id);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.schedule_rounded),
                        label: Text('Басы ${_fmt(start)}'),
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: ctx,
                            initialTime: start,
                          );
                          if (ctx.mounted && t != null) setS(() => start = t);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.schedule_rounded),
                        label: Text('Соңы ${_fmt(end)}'),
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: ctx,
                            initialTime: end,
                          );
                          if (ctx.mounted && t != null) setS(() => end = t);
                        },
                      ),
                    ),
                  ],
                ),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: subjectId == null || saving
                        ? null
                        : () async {
                            if (_fmt(start).compareTo(_fmt(end)) >= 0) {
                              setS(
                                () => error = 'Аяқталу уақыты басталу уақытынан кейін болуы керек',
                              );
                              return;
                            }
                            setS(() {
                              saving = true;
                              error = null;
                            });
                            try {
                              await ctx.read<TaskProvider>().addScheduleItem(
                                ScheduleItem(
                                  subjectId: subjectId!,
                                  dayOfWeek: _day,
                                  startTime: _fmt(start),
                                  endTime: _fmt(end),
                                ),
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                            } catch (_) {
                              if (ctx.mounted) {
                                setS(() {
                                  saving = false;
                                  error = 'Сабақ сақталмады. Қайталап көріңіз.';
                                });
                              }
                            }
                          },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Сақтау'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();
    final lessons = p.scheduleOf(_day);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 20,
              20,
              24,
            ),
            decoration: const BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF16483F),Color(0xFF307967)]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Сабақ кестесі',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_full[_day - 1]} • ${lessons.length} сабақ',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (var d = 1; d <= 7; d++)
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _day = d),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: d == _day ? Colors.white : Colors.white24,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(
                                _short[d - 1],
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: d == _day
                                      ? AppColors.primary
                                      : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: lessons.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.free_breakfast_rounded,
                          size: 56,
                          color: AppColors.primary,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Бұл күні сабақ жоқ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    itemCount: lessons.length,
                    itemBuilder: (context, i) => _LessonCard(
                      item: lessons[i],
                      onDelete: () => p.deleteScheduleItem(lessons[i].id!),
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        onPressed: _addLesson,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Сабақ қосу'),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.item, required this.onDelete});

  final ScheduleItem item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = Color(item.color ?? 0xFF6C4DFF);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                item.startTime,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.endTime,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Container(
            width: 5,
            height: 44,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.subjectName ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                if ((item.room ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.meeting_room_rounded,
                        size: 14,
                        color: AppColors.muted,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          item.room!,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.muted,
            ),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
