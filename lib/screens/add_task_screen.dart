import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme.dart';

import '../widgets/add_subject_dialog.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, this.task});

  final Task? task; // null болса жаңа тапсырма, әйтпесе өзгерту

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  static const _palette = [
    0xFF6C4DFF, 0xFFFF7AB6, 0xFF00BFA6, 0xFFFFA726, 0xFF42A5F5, 0xFFEF5350,
  ];

  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  DateTime _deadline = DateTime.now().add(const Duration(days: 1));
  Priority _priority = Priority.medium;
  int? _subjectId;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    if (t != null) {
      _titleCtrl.text = t.title;
      _descCtrl.text = t.description;
      _deadline = t.deadline;
      _priority = t.priority;
      _subjectId = t.subjectId;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
  );

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(t,
        style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
            color: AppColors.ink)),
  );

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (time == null || !mounted) return;
    setState(() {
      _deadline =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _quick(int days) {
    final n = DateTime.now();
    setState(() => _deadline = DateTime(n.year, n.month, n.day + days, 23, 59));
  }

  Future<void> _addSubject() async {
    final nameCtrl = TextEditingController();
    int color = _palette.first;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Жаңа пән'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Пән атауы'),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  for (final c in _palette)
                    GestureDetector(
                      onTap: () => setD(() => color = c),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: Color(c),
                        child: color == c
                            ? const Icon(Icons.check,
                            size: 16, color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Болдырмау')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Қосу')),
          ],
        ),
      ),
    );
    if (ok != true || nameCtrl.text.trim().isEmpty || !mounted) return;
    final id = await context
        .read<TaskProvider>()
        .addSubject(Subject(name: nameCtrl.text.trim(), color: color));
    if (mounted) setState(() => _subjectId = id);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<TaskProvider>();
    final old = widget.task;
    try {
      if (old == null) {
        await provider.addTask(Task(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          deadline: _deadline,
          priority: _priority,
          subjectId: _subjectId,
        ));
      } else {
        await provider.updateTask(Task(
          id: old.id,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          deadline: _deadline,
          priority: _priority,
          subjectId: _subjectId,
          isDone: old.isDone,
        ));
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFEF5350),
          content: Text('Қате: $e'),
        ),
      );
    }
  }

  Widget _prioTile(Priority p) {
    final c = priorityColor(p);
    final sel = _priority == p;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _priority = p),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: sel ? c : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(Icons.flag_rounded, color: sel ? Colors.white : c),
              const SizedBox(height: 4),
              Text(
                priorityLabel(p),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: sel ? Colors.white : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjects = context.watch<TaskProvider>().subjects;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(widget.task == null ? 'Жаңа тапсырма' : 'Тапсырманы өзгерту',
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: _dec('Не істеу керек?', Icons.edit_rounded),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Атауын жазыңыз' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: _dec('Сипаттама (міндетті емес)', Icons.notes_rounded),
            ),
            _label('Пән'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in subjects)
                  InputChip(
                    label: Text(s.name),
                    selected: _subjectId == s.id,
                    showCheckmark: false,
                    selectedColor: Color(s.color),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _subjectId == s.id ? Colors.white : AppColors.ink,
                    ),
                    deleteIcon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: _subjectId == s.id ? Colors.white : AppColors.muted,
                    ),
                    onSelected: (sel) => setState(() => _subjectId = sel ? s.id : null),
                    onDeleted: () async {
                      final deleted = await confirmDeleteSubject(context, s);
                      if (deleted && mounted && _subjectId == s.id) {
                        setState(() => _subjectId = null);
                      }
                    },
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Жаңа пән'),
                  backgroundColor: Colors.white,
                  side: BorderSide.none,
                  onPressed: _addSubject,
                ),
              ],
            ),
            _label('Дедлайн'),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _pickDeadline,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                            gradient: headerGradient, shape: BoxShape.circle),
                        child: const Icon(Icons.event_rounded,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        DateFormat('dd.MM.yyyy  HH:mm').format(_deadline),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                    label: const Text('Бүгін'),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    onPressed: () => _quick(0)),
                ActionChip(
                    label: const Text('Ертең'),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    onPressed: () => _quick(1)),
                ActionChip(
                    label: const Text('1 аптадан кейін'),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    onPressed: () => _quick(7)),
              ],
            ),
            _label('Маңыздылығы'),
            Row(
              children: [
                _prioTile(Priority.low),
                _prioTile(Priority.medium),
                _prioTile(Priority.high),
              ],
            ),
            const SizedBox(height: 28),
            Material(
              color: Colors.transparent,
              child: Ink(
                decoration: BoxDecoration(
                  gradient: headerGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: _save,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(widget.task == null ? 'Сақтау' : 'Өзгерісті сақтау',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}