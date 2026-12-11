import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/task_provider.dart';

const subjectPalette = [
  0xFF6C4DFF, 0xFFFF7AB6, 0xFF00BFA6, 0xFFFFA726, 0xFF42A5F5, 0xFFEF5350,
];

/// subject == null → жаңа пән қосады, әйтпесе бар пәнді өзгертеді.
/// Пәннің id-ін қайтарады (болдырмаса null).
Future<int?> showAddSubjectDialog(BuildContext context,
    {Subject? subject}) async {
  final nameCtrl = TextEditingController(text: subject?.name ?? '');
  final roomCtrl = TextEditingController(text: subject?.room ?? '');
  int color = subject?.color ?? subjectPalette.first;

  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        title: Text(subject == null ? 'Жаңа пән' : 'Пәнді өзгерту'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Пән атауы'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: roomCtrl,
              decoration:
              const InputDecoration(hintText: 'Кабинет (міндетті емес)'),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              children: [
                for (final c in subjectPalette)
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
              child: Text(subject == null ? 'Қосу' : 'Сақтау')),
        ],
      ),
    ),
  );

  final name = nameCtrl.text.trim();
  final room = roomCtrl.text.trim();

  if (ok != true || name.isEmpty || !context.mounted) return null;

  final provider = context.read<TaskProvider>();
  if (subject == null) {
    return provider.addSubject(Subject(name: name, room: room, color: color));
  }
  await provider.updateSubject(
      Subject(id: subject.id, name: name, room: room, color: color));
  return subject.id;
}
/// Показывает подтверждение и удаляет предмет. Возвращает true, если удалён.
Future<bool> confirmDeleteSubject(BuildContext context, Subject s) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Пәнді өшіру'),
      content: Text(
          '"${s.name}" өшірілсін бе?\n\nОның сабақтары кестеден жойылады, '
              'тапсырмалары "Пәнсіз" болып қалады.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Болдырмау')),
        FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEF5350)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Өшіру')),
      ],
    ),
  );
  if (ok == true && context.mounted) {
    await context.read<TaskProvider>().deleteSubject(s.id!);
    return true;
  }
  return false;
}