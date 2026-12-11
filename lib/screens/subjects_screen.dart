import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../providers/task_provider.dart';
import '../theme.dart';
import '../widgets/add_subject_dialog.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Subject s) async {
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
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TaskProvider>();
    final subjects = p.subjects;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: const Text('Пәндер',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: subjects.isEmpty
          ? const Center(
          child: Text('Пәндер әлі жоқ',
              style: TextStyle(color: AppColors.muted)))
          : ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: subjects.length,
        itemBuilder: (context, i) {
          final s = subjects[i];
          final c = Color(s.color);
          final taskCount =
              p.tasks.where((t) => t.subjectId == s.id).length;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: c.withValues(alpha: 0.14),
                    blurRadius: 16,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: ListTile(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: CircleAvatar(
                backgroundColor: c.withValues(alpha: 0.15),
                child: Icon(Icons.menu_book_rounded, color: c),
              ),
              title: Text(s.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink)),
              subtitle: Text(
                '${s.room.isEmpty ? 'Кабинет жоқ' : s.room} • $taskCount тапсырма',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => showAddSubjectDialog(context, subject: s),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.muted),
                onPressed: () => _confirmDelete(context, s),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        onPressed: () => showAddSubjectDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Жаңа пән'),
      ),
    );
  }
}