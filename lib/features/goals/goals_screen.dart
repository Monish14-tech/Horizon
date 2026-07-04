import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/goal_model.dart';
import '../../widgets/shared_components.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _box = Hive.box<GoalModel>('goals_v2');

  void _addGoal() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('New Goal', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'What do you want to achieve?'),
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          onSubmitted: (_) => _save(dialogCtx, ctrl),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.violet, foregroundColor: Colors.white),
            onPressed: () => _save(dialogCtx, ctrl),
            child: const Text('Add Goal'),
          ),
        ],
      ),
    );
  }

  void _save(BuildContext dialogCtx, TextEditingController ctrl) {
    final text = ctrl.text.trim();
    if (text.isNotEmpty) {
      final g = GoalModel(id: const Uuid().v4(), title: text);
      _box.put(g.id, g);
    }
    Navigator.of(dialogCtx).pop();
  }

  void _toggle(GoalModel g) {
    _box.put(g.id, GoalModel(id: g.id, title: g.title, isCompleted: !g.isCompleted));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111828);
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'goals_fab',
        onPressed: _addGoal,
        backgroundColor: AppTheme.violet,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Add Goal', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Goals', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: textColor)),
              Text('Track your personal milestones', style: GoogleFonts.inter(fontSize: 13, color: subColor)),
            ]),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _box.listenable(),
              builder: (_, Box<GoalModel> box, __) {
                final all = box.values.toList().reversed.toList();
                final done = all.where((g) => g.isCompleted).length;
                final total = all.length;
                final pct = total == 0 ? 0.0 : done / total;

                if (all.isEmpty) {
                  return Center(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text('🎯', style: TextStyle(fontSize: 56)),
                      const SizedBox(height: 16),
                      Text('No goals yet.', style: GoogleFonts.outfit(fontSize: 18, color: subColor)),
                      Text('Tap "Add Goal" to begin.', style: GoogleFonts.inter(fontSize: 14, color: subColor.withOpacity(0.6))),
                    ]),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  children: [
                    ProgressOverview(
                      label: 'Goal Completion', pct: pct,
                      done: done, total: total, color: AppTheme.violet, isDark: isDark,
                    ),
                    const SizedBox(height: 20),

                    if (all.any((g) => !g.isCompleted)) ...[
                      SectionHeader('Pending', isDark),
                      const SizedBox(height: 8),
                      ...all.where((g) => !g.isCompleted).map((g) => _GoalTile(
                        goal: g, isDark: isDark,
                        onToggle: () => _toggle(g),
                        onDelete: () => _box.delete(g.id),
                      )),
                      const SizedBox(height: 16),
                    ],

                    if (all.any((g) => g.isCompleted)) ...[
                      SectionHeader('Completed', isDark),
                      const SizedBox(height: 8),
                      ...all.where((g) => g.isCompleted).map((g) => _GoalTile(
                        goal: g, isDark: isDark,
                        onToggle: () => _toggle(g),
                        onDelete: () => _box.delete(g.id),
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

class _GoalTile extends StatelessWidget {
  final GoalModel goal;
  final bool isDark;
  final VoidCallback onToggle, onDelete;

  const _GoalTile({required this.goal, required this.isDark, required this.onToggle, required this.onDelete});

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
            color: goal.isCompleted
                ? AppTheme.violet.withOpacity(0.3)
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
                border: Border.all(
                  color: goal.isCompleted ? AppTheme.violet : Colors.grey.withOpacity(0.5), width: 2),
                color: goal.isCompleted ? AppTheme.violet : Colors.transparent,
              ),
              child: goal.isCompleted ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: GestureDetector(
              onTap: onToggle,
              child: Text(goal.title,
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w500,
                    color: goal.isCompleted ? Colors.grey : titleColor,
                    decoration: goal.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                  )),
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.coral.withOpacity(0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.delete_outline_rounded, size: 16, color: AppTheme.coral),
            ),
          ),
        ]),
      ),
    );
  }
}
