import 'dart:io';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/finance_model.dart';
import '../../data/models/goal_model.dart';
import '../../data/models/study_task_model.dart';
import '../../data/services/user_prefs.dart';

// ─── Battery Provider ─────────────────────────────────────
final _battery = Battery();

final batteryProvider = StreamProvider<Map<String, dynamic>>((ref) async* {
  Future<Map<String, dynamic>> getBattery() async {
    try {
      final level = await _battery.batteryLevel;
      final state = await _battery.batteryState;
      final isCharging = state == BatteryState.charging || state == BatteryState.full;
      return {'level': level, 'isCharging': isCharging};
    } catch (_) {
      return {'level': 0, 'isCharging': false};
    }
  }

  yield await getBattery();
  yield* _battery.onBatteryStateChanged.asyncMap((_) => getBattery());
});

// ─── Dashboard Screen ─────────────────────────────────────
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppTheme.bgPrimary : const Color(0xFFF4F5FA);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            _buildHeader(context, isDark),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _DailyScoreCard(),
                  const SizedBox(height: 16),
                  _buildSectionLabel('Quick Stats', context),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _FinanceCard()),
                    const SizedBox(width: 12),
                    Expanded(child: _GoalsCard()),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: _StudyCard()),
                    const SizedBox(width: 12),
                    Expanded(child: _BatteryCard(ref: ref)),
                  ]),
                  const SizedBox(height: 16),
                  _buildSectionLabel('Today\'s Focus', context),
                  const SizedBox(height: 10),
                  _PrimaryGoalCard(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text, BuildContext context) {
    return Text(text,
        style: GoogleFonts.outfit(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.textMuted,
            letterSpacing: 0.8));
  }

  SliverAppBar _buildHeader(BuildContext context, bool isDark) {
    final h = DateTime.now().hour;
    final greeting = h < 12 ? 'Good Morning' : h < 17 ? 'Good Afternoon' : 'Good Evening';
    final now = DateTime.now();
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final dateStr = '${now.day} ${months[now.month - 1]} ${now.year}';

    return SliverAppBar(
      pinned: true,
      backgroundColor: (isDark ? AppTheme.bgPrimary : Colors.white).withOpacity(0.95),
      expandedHeight: 0,
      toolbarHeight: 70,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$greeting, ${UserPrefs.userName} 👋',
                      style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF111828))),
                  Text(dateStr,
                      style: GoogleFonts.inter(
                          fontSize: 11,
                          color: AppTheme.textMuted)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => context.go('/settings'),
              child: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  gradient: UserPrefs.profileImagePath.isEmpty ? AppTheme.gradViolet : null,
                  shape: BoxShape.circle,
                  boxShadow: AppTheme.glowViolet,
                ),
                child: ClipOval(
                  child: UserPrefs.profileImagePath.isNotEmpty
                      ? Image.file(
                          File(UserPrefs.profileImagePath),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _fallbackAvatar(),
                        )
                      : _fallbackAvatar(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fallbackAvatar() {
    return Container(
      color: Colors.transparent,
      alignment: Alignment.center,
      child: Text(
        UserPrefs.userName.isNotEmpty
            ? UserPrefs.userName[0].toUpperCase()
            : 'H',
        style: GoogleFonts.outfit(
            fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
      ),
    );
  }
}

// ─── Daily Score Card ─────────────────────────────────────
class _DailyScoreCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder(
      valueListenable: Hive.box<GoalModel>('goals_v2').listenable(),
      builder: (_, Box<GoalModel> gBox, __) {
        return ValueListenableBuilder(
          valueListenable: Hive.box<StudyTask>('study_tasks').listenable(),
          builder: (_, Box<StudyTask> sBox, __) {
            final goals = gBox.values.toList();
            final studyTasks = sBox.values.toList();

            final goalPct = goals.isEmpty
                ? 0
                : (goals.where((g) => g.isCompleted).length / goals.length * 100).round();
            final studyPct = studyTasks.isEmpty
                ? 0
                : (studyTasks.where((s) => s.isCompleted).length / studyTasks.length * 100).round();

            final overallScore = ((goalPct + studyPct) / 2).round();

            return _DashCard(
              isDark: isDark,
              child: Row(children: [
                // Score Ring
                SizedBox(
                  width: 80, height: 80,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: overallScore / 100,
                        backgroundColor: Colors.white.withOpacity(0.06),
                        valueColor: const AlwaysStoppedAnimation(AppTheme.violet),
                        strokeWidth: 7,
                        strokeCap: StrokeCap.round,
                      ),
                      Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text('$overallScore',
                              style: GoogleFonts.outfit(
                                  fontSize: 22, fontWeight: FontWeight.w900, height: 1,
                                  color: isDark ? Colors.white : const Color(0xFF111828))),
                          Text('/100',
                              style: GoogleFonts.inter(fontSize: 9, color: AppTheme.textMuted)),
                        ]),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("Today's Score",
                        style: GoogleFonts.outfit(
                            fontSize: 15, fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : const Color(0xFF111828))),
                    const SizedBox(height: 4),
                    Text('Based on your real activity',
                        style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
                    const SizedBox(height: 12),
                    _ScoreBar('Goals', goalPct, AppTheme.violet, isDark),
                    const SizedBox(height: 6),
                    _ScoreBar('Study', studyPct, AppTheme.cyan, isDark),
                  ]),
                ),
              ]),
            );
          },
        );
      },
    );
  }
}

Widget _ScoreBar(String label, int value, Color color, bool isDark) {
  final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);
  return Row(children: [
    SizedBox(
        width: 40,
        child: Text(label,
            style: GoogleFonts.inter(
                fontSize: 10,
                color: subColor))),
    Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: LinearProgressIndicator(
          value: value / 100,
          backgroundColor: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06),
          valueColor: AlwaysStoppedAnimation(color),
          minHeight: 5,
        ),
      ),
    ),
    const SizedBox(width: 8),
    Text('$value',
        style: GoogleFonts.outfit(
            fontSize: 10, fontWeight: FontWeight.w700, color: color)),
  ]);
}

// ─── Finance Card ─────────────────────────────────────────
class _FinanceCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder(
      valueListenable: Hive.box<FinanceModel>('finances_v2').listenable(),
      builder: (_, Box<FinanceModel> box, __) {
        final expenses = box.values.toList();
        final totalSpent = expenses.fold(0.0, (s, e) => s + e.amount);
        final budget = UserPrefs.weeklyBudget.toDouble();
        final pct = budget > 0 ? (totalSpent / budget).clamp(0.0, 1.0) : 0.0;
        final color = pct > 0.9 ? AppTheme.coral : AppTheme.amber;
        final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);
        final labelColor = isDark ? const Color(0x4DFFFFFF) : const Color(0xFF888888);

        return _DashCard(
          isDark: isDark,
          onTap: () {},
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _CardIcon('💰', AppTheme.amber, isDark),
              const SizedBox(width: 8),
              Text('FINANCE',
                  style: GoogleFonts.outfit(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      color: labelColor, letterSpacing: 0.5)),
            ]),
            const SizedBox(height: 14),
            Text('₹${totalSpent.toStringAsFixed(0)}',
                style: GoogleFonts.outfit(
                    fontSize: 28, fontWeight: FontWeight.w900, color: color, height: 1)),
            Text('of ₹${budget.toStringAsFixed(0)}',
                style: GoogleFonts.inter(fontSize: 11, color: subColor)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: isDark ? Colors.white.withOpacity(0.07) : Colors.black.withOpacity(0.06),
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              budget <= 0
                  ? 'Set a budget in Finance'
                  : pct >= 1
                      ? 'Budget exceeded!'
                      : '${(pct * 100).toInt()}% used',
              style: GoogleFonts.inter(
                  fontSize: 11,
                  color: pct >= 1 ? AppTheme.coral : subColor),
            ),
          ]),
        );
      },
    );
  }
}

// ─── Goals Card ───────────────────────────────────────────
class _GoalsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);
    final labelColor = isDark ? const Color(0x4DFFFFFF) : const Color(0xFF888888);

    return ValueListenableBuilder(
      valueListenable: Hive.box<GoalModel>('goals_v2').listenable(),
      builder: (_, Box<GoalModel> box, __) {
        final goals = box.values.toList();
        final done = goals.where((g) => g.isCompleted).length;
        final total = goals.length;
        final pct = total == 0 ? 0.0 : done / total;

        return _DashCard(
          isDark: isDark,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _CardIcon('🎯', AppTheme.violet, isDark),
              const SizedBox(width: 8),
              Text('GOALS',
                  style: GoogleFonts.outfit(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      color: labelColor, letterSpacing: 0.5)),
            ]),
            const SizedBox(height: 14),
            Text(total == 0 ? '0%' : '${(pct * 100).round()}%',
                style: GoogleFonts.outfit(
                    fontSize: 28, fontWeight: FontWeight.w900,
                    color: AppTheme.violet, height: 1)),
            Text(total == 0 ? 'No goals set' : '$done of $total done',
                style: GoogleFonts.inter(fontSize: 11, color: subColor)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: isDark ? Colors.white.withOpacity(0.07) : Colors.black.withOpacity(0.06),
                valueColor: const AlwaysStoppedAnimation(AppTheme.violet),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              total == 0 ? 'Add goals first' : pct == 1.0 ? 'All done! 🎉' : 'Keep going!',
              style: GoogleFonts.inter(fontSize: 11, color: subColor),
            ),
          ]),
        );
      },
    );
  }
}

// ─── Study Card ───────────────────────────────────────────
class _StudyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);
    final labelColor = isDark ? const Color(0x4DFFFFFF) : const Color(0xFF888888);

    return ValueListenableBuilder(
      valueListenable: Hive.box<StudyTask>('study_tasks').listenable(),
      builder: (_, Box<StudyTask> box, __) {
        final tasks = box.values.where((t) => !t.isExpired).toList();
        final done = tasks.where((t) => t.isCompleted).length;
        final total = tasks.length;
        final pct = total == 0 ? 0.0 : done / total;

        return _DashCard(
          isDark: isDark,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _CardIcon('📚', AppTheme.coral, isDark),
              const SizedBox(width: 8),
              Text('STUDY',
                  style: GoogleFonts.outfit(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      color: labelColor, letterSpacing: 0.5)),
            ]),
            const SizedBox(height: 14),
            Text(total == 0 ? '0%' : '${(pct * 100).round()}%',
                style: GoogleFonts.outfit(
                    fontSize: 28, fontWeight: FontWeight.w900,
                    color: AppTheme.coral, height: 1)),
            Text(total == 0 ? 'No tasks added' : '$done of $total done',
                style: GoogleFonts.inter(fontSize: 11, color: subColor)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: isDark ? Colors.white.withOpacity(0.07) : Colors.black.withOpacity(0.06),
                valueColor: const AlwaysStoppedAnimation(AppTheme.coral),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              total == 0 ? 'Add tasks in Study' : '$done tasks completed',
              style: GoogleFonts.inter(fontSize: 11, color: subColor),
            ),
          ]),
        );
      },
    );
  }
}

// ─── Battery Card ─────────────────────────────────────────
class _BatteryCard extends StatelessWidget {
  final WidgetRef ref;
  const _BatteryCard({required this.ref});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final async = ref.watch(batteryProvider);

    return async.when(
      loading: () => _DashCard(
        isDark: isDark,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            _CardIcon('🔋', AppTheme.green, isDark),
            const SizedBox(width: 8),
            Text('BATTERY',
                style: GoogleFonts.outfit(
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted, letterSpacing: 0.5)),
          ]),
          const SizedBox(height: 20),
          const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.green)),
        ]),
      ),
      error: (_, __) => _DashCard(
        isDark: isDark,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            _CardIcon('🔋', AppTheme.green, isDark),
            const SizedBox(width: 8),
            Text('BATTERY',
                style: GoogleFonts.outfit(
                    fontSize: 11, fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted, letterSpacing: 0.5)),
          ]),
          const SizedBox(height: 14),
          Text('N/A', style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.green)),
          Text('Cannot read battery', style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
        ]),
      ),
      data: (b) {
        final level = b['level'] as int;
        final isCharging = b['isCharging'] as bool;
        final color = level > 50 ? AppTheme.green : level > 20 ? AppTheme.amber : AppTheme.coral;

        return _DashCard(
          isDark: isDark,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _CardIcon(level > 20 ? '🔋' : '🪫', color, isDark),
              const SizedBox(width: 8),
              Text('BATTERY',
                  style: GoogleFonts.outfit(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted, letterSpacing: 0.5)),
            ]),
            const SizedBox(height: 14),
            Text('$level%',
                style: GoogleFonts.outfit(
                    fontSize: 28, fontWeight: FontWeight.w900, color: color, height: 1)),
            Text(isCharging ? '⚡ Charging' : 'Discharging',
                style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted)),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: level / 100,
                backgroundColor: Colors.white.withOpacity(0.07),
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              level > 80 ? 'Great battery life' : level > 20 ? 'Consider charging' : 'Charge now!',
              style: GoogleFonts.inter(fontSize: 11, color: AppTheme.textMuted),
            ),
          ]),
        );
      },
    );
  }
}

// ─── Primary Goal Card ────────────────────────────────────
class _PrimaryGoalCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder(
      valueListenable: Hive.box<GoalModel>('goals_v2').listenable(),
      builder: (_, Box<GoalModel> box, __) {
        final goals = box.values.toList();
        final done = goals.where((g) => g.isCompleted).length;
        final total = goals.length;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppTheme.gradViolet,
            borderRadius: BorderRadius.circular(20),
            boxShadow: AppTheme.glowViolet,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('🎯', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Text('PRIMARY FOCUS',
                  style: GoogleFonts.outfit(
                      fontSize: 12, fontWeight: FontWeight.w700,
                      color: Colors.white.withOpacity(0.8), letterSpacing: 0.5)),
              const Spacer(),
              if (total > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text('$done/$total',
                      style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
            ]),
            const SizedBox(height: 14),
            Text(
              UserPrefs.primaryGoal,
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
            ),
            if (total > 0) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: LinearProgressIndicator(
                  value: done / total,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                done == total
                    ? '🎉 All goals achieved today!'
                    : '${total - done} goals remaining',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withOpacity(0.8)),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Text('Add goals to track your progress',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withOpacity(0.7))),
            ],
          ]),
        );
      },
    );
  }
}

// ─── Shared Widgets ───────────────────────────────────────
class _DashCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final VoidCallback? onTap;

  const _DashCard({required this.child, required this.isDark, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.bgSecondary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppTheme.border : Colors.black.withOpacity(0.05),
          ),
          boxShadow: isDark
              ? []
              : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: child,
      ),
    );
  }
}

Widget _CardIcon(String emoji, Color color, bool isDark) {
  return Container(
    width: 32, height: 32,
    decoration: BoxDecoration(
      color: color.withOpacity(isDark ? 0.15 : 0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Center(child: Text(emoji, style: const TextStyle(fontSize: 16))),
  );
}
