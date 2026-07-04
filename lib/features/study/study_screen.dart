import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/study_task_model.dart';
import '../../widgets/shared_components.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  final _box = Hive.box<StudyTask>('study_tasks');

  @override
  void initState() {
    super.initState();
    _purgeExpired();
  }

  // Delete tasks older than 24 hours automatically
  void _purgeExpired() {
    final expired = _box.values.where((t) => t.isExpired).map((t) => t.id).toList();
    for (final id in expired) {
      _box.delete(id);
    }
  }

  void _addTask() {
    final ctrl = TextEditingController();
    // Use a local navigator key so we don't pop the app shell
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add Study Task', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Complete Chapter 5...'),
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          onSubmitted: (_) => _save(dialogCtx, ctrl),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.coral, foregroundColor: Colors.white),
            onPressed: () => _save(dialogCtx, ctrl),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _save(BuildContext dialogCtx, TextEditingController ctrl) {
    final text = ctrl.text.trim();
    if (text.isNotEmpty) {
      final task = StudyTask(id: const Uuid().v4(), title: text);
      _box.put(task.id, task);
    }
    Navigator.of(dialogCtx).pop();
  }

  void _toggle(StudyTask task) {
    _box.put(task.id, StudyTask(
      id: task.id,
      title: task.title,
      isCompleted: !task.isCompleted,
      createdAt: task.createdAt,
    ));
  }

  void _delete(String id) => _box.delete(id);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111828);
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'study_fab',
        onPressed: _addTask,
        backgroundColor: AppTheme.coral,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Add Task', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Study Plan', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: textColor)),
              Text('Tasks expire after 24 hours', style: GoogleFonts.inter(fontSize: 13, color: subColor)),
            ]),
          ),

          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _box.listenable(),
              builder: (_, Box<StudyTask> box, __) {
                // Purge expired inline too for immediate UI sync
                final all = box.values.where((t) => !t.isExpired).toList().reversed.toList();
                final done = all.where((t) => t.isCompleted).length;
                final total = all.length;
                final pct = total == 0 ? 0.0 : done / total;

                if (all.isEmpty) {
                  return Center(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('📚', style: TextStyle(fontSize: 56)),
                      const SizedBox(height: 16),
                      Text('No study tasks yet.', style: GoogleFonts.outfit(fontSize: 18, color: subColor)),
                      Text('Tap "Add Task" to get started.', style: GoogleFonts.inter(fontSize: 14, color: subColor.withOpacity(0.6))),
                    ]),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  children: [
                    ProgressOverview(label: 'Study Progress', pct: pct, done: done, total: total, color: AppTheme.coral, isDark: isDark),
                    const SizedBox(height: 20),

                    if (all.any((t) => !t.isCompleted)) ...[
                      SectionHeader('Pending', isDark),
                      const SizedBox(height: 8),
                      ...all.where((t) => !t.isCompleted).map((t) => _TaskTile(
                        task: t, color: AppTheme.coral, isDark: isDark,
                        onToggle: () => _toggle(t), onDelete: () => _delete(t.id),
                      )),
                      const SizedBox(height: 16),
                    ],

                    if (all.any((t) => t.isCompleted)) ...[
                      SectionHeader('Completed', isDark),
                      const SizedBox(height: 8),
                      ...all.where((t) => t.isCompleted).map((t) => _TaskTile(
                        task: t, color: AppTheme.coral, isDark: isDark,
                        onToggle: () => _toggle(t), onDelete: () => _delete(t.id),
                      )),
                    ],
                    const SizedBox(height: 80),
                  ],
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final StudyTask task;
  final Color color;
  final bool isDark;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _TaskTile({
    required this.task, required this.color, required this.isDark,
    required this.onToggle, required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? Colors.white : const Color(0xFF111828);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.bgSecondary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.isCompleted
                ? color.withOpacity(0.3)
                : (isDark ? AppTheme.border : Colors.black.withOpacity(0.07)),
          ),
          boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
        ),
        child: Row(children: [
          GestureDetector(
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24, height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: task.isCompleted ? color : Colors.grey.withOpacity(0.5), width: 2),
                color: task.isCompleted ? color : Colors.transparent,
              ),
              child: task.isCompleted ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: GestureDetector(
              onTap: onToggle,
              child: Text(task.title,
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w500,
                    color: task.isCompleted ? Colors.grey : titleColor,
                    decoration: task.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                  )),
            ),
          ),
          // Delete button
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.coral.withOpacity(0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.delete_outline_rounded, size: 16, color: AppTheme.coral),
            ),
          ),
        ]),
      ),
    );
  }
}
