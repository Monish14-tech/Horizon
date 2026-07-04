import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/goal_model.dart';
import '../../data/models/finance_model.dart';
import '../../data/models/study_task_model.dart';
import '../../data/services/user_prefs.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111828);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Analytics', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: textColor)),
            Text('Your real performance overview', style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary)),
            const SizedBox(height: 24),

            ValueListenableBuilder(
              valueListenable: Hive.box<GoalModel>('goals_v2').listenable(),
              builder: (_, Box<GoalModel> gBox, __) {
                return ValueListenableBuilder(
                  valueListenable: Hive.box<FinanceModel>('finances_v2').listenable(),
                  builder: (_, Box<FinanceModel> fBox, __) {
                    return ValueListenableBuilder(
                      valueListenable: Hive.box<StudyTask>('study_tasks').listenable(),
                      builder: (_, Box<StudyTask> sBox, __) {
                        final goals = gBox.values.toList();
                        final expenses = fBox.values.toList();
                        final study = sBox.values.toList();

                        final goalDone = goals.where((g) => g.isCompleted).length;
                        final goalTotal = goals.length;
                        final goalPct = goalTotal == 0 ? 0 : (goalDone / goalTotal * 100).round();

                        final studyDone = study.where((s) => s.isCompleted).length;
                        final studyTotal = study.length;
                        final studyPct = studyTotal == 0 ? 0 : (studyDone / studyTotal * 100).round();

                        final totalSpent = expenses.fold(0.0, (s, e) => s + e.amount);
                        final budget = UserPrefs.weeklyBudget.toDouble();
                        final spentPct = budget > 0 ? (totalSpent / budget * 100).round() : 0;

                        final overallScore = ((goalPct + studyPct) / 2).round();

                        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          // Overall score
                          _StatCard(
                            isDark: isDark,
                            child: Row(children: [
                              SizedBox(
                                width: 80, height: 80,
                                child: Stack(fit: StackFit.expand, children: [
                                  CircularProgressIndicator(
                                    value: overallScore / 100,
                                    backgroundColor: Colors.white.withOpacity(0.06),
                                    valueColor: const AlwaysStoppedAnimation(AppTheme.violet),
                                    strokeWidth: 7,
                                    strokeCap: StrokeCap.round,
                                  ),
                                  Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                                    Text('$overallScore', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: textColor, height: 1)),
                                    Text('/100', style: GoogleFonts.inter(fontSize: 9, color: AppTheme.textMuted)),
                                  ])),
                                ]),
                              ),
                              const SizedBox(width: 20),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Overall Score', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: textColor)),
                                const SizedBox(height: 4),
                                Text('Based on real activity today', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted)),
                                const SizedBox(height: 12),
                                _MiniBar('Goals', goalPct, AppTheme.violet),
                                const SizedBox(height: 6),
                                _MiniBar('Study', studyPct, AppTheme.coral),
                              ])),
                            ]),
                          ),
                          const SizedBox(height: 16),

                          // Three stat cards
                          Row(children: [
                            Expanded(child: _SmallStat(label: 'Goals Done', value: '$goalPct%', sub: '$goalDone of $goalTotal', color: AppTheme.violet, isDark: isDark)),
                            const SizedBox(width: 12),
                            Expanded(child: _SmallStat(label: 'Study Done', value: '$studyPct%', sub: '$studyDone of $studyTotal', color: AppTheme.coral, isDark: isDark)),
                            const SizedBox(width: 12),
                            Expanded(child: _SmallStat(label: 'Budget Used', value: '$spentPct%', sub: '₹${totalSpent.toStringAsFixed(0)}', color: AppTheme.amber, isDark: isDark)),
                          ]),
                          const SizedBox(height: 20),

                          // Chart
                          _StatCard(
                            isDark: isDark,
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('Progress Overview', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
                              const SizedBox(height: 20),
                              SizedBox(
                                height: 160,
                                child: BarChart(
                                  BarChartData(
                                    borderData: FlBorderData(show: false),
                                    gridData: const FlGridData(show: false),
                                    titlesData: FlTitlesData(
                                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, _) {
                                            const labels = ['Goals', 'Study', 'Budget'];
                                            if (value.toInt() < labels.length) {
                                              return Padding(
                                                padding: const EdgeInsets.only(top: 8),
                                                child: Text(labels[value.toInt()],
                                                    style: GoogleFonts.inter(fontSize: 10, color: AppTheme.textMuted)),
                                              );
                                            }
                                            return const SizedBox();
                                          },
                                        ),
                                      ),
                                    ),
                                    barGroups: [
                                      _bar(0, goalPct.toDouble(), AppTheme.violet),
                                      _bar(1, studyPct.toDouble(), AppTheme.coral),
                                      _bar(2, spentPct.toDouble(), AppTheme.amber),
                                    ],
                                  ),
                                ),
                              ),
                            ]),
                          ),
                          const SizedBox(height: 16),

                          // Insight
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppTheme.violet.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.violet.withOpacity(0.2)),
                            ),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              const Text('💡', style: TextStyle(fontSize: 20)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Smart Insight', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.violet)),
                                  const SizedBox(height: 4),
                                  Text(
                                    _insight(goalPct, studyPct, spentPct),
                                    style: GoogleFonts.inter(fontSize: 13, color: textColor, height: 1.4),
                                  ),
                                ]),
                              ),
                            ]),
                          ),
                        ]);
                      },
                    );
                  },
                );
              },
            ),
          ]),
        ),
      ),
    );
  }

  BarChartGroupData _bar(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y.clamp(0, 100),
          color: color,
          width: 28,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: color.withOpacity(0.08),
          ),
        ),
      ],
    );
  }

  String _insight(int goalPct, int studyPct, int spentPct) {
    if (goalPct == 0 && studyPct == 0) {
      return 'Start by completing some goals and study tasks to see your real score improve!';
    }
    if (spentPct > 90) {
      return 'You\'re close to your budget limit. Try to cut spending for the rest of the week.';
    }
    if (goalPct < 40) {
      return 'Your goal completion is low. Break them into smaller steps to build momentum.';
    }
    if (studyPct > 70) {
      return 'Excellent study progress! Keep this pace and you\'ll be well prepared.';
    }
    return 'Good progress overall. Focus on closing out pending goals and study tasks today.';
  }
}

Widget _MiniBar(String label, int value, Color color) {
  return Row(children: [
    SizedBox(width: 36, child: Text(label, style: GoogleFonts.inter(fontSize: 10, color: AppTheme.textSecondary))),
    Expanded(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: LinearProgressIndicator(
          value: value / 100,
          backgroundColor: Colors.white.withOpacity(0.06),
          valueColor: AlwaysStoppedAnimation(color),
          minHeight: 5,
        ),
      ),
    ),
    const SizedBox(width: 8),
    Text('$value', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
  ]);
}

class _SmallStat extends StatelessWidget {
  final String label, value, sub;
  final Color color;
  final bool isDark;

  const _SmallStat({required this.label, required this.value, required this.sub, required this.color, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.bgSecondary : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppTheme.border : Colors.black.withOpacity(0.05)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: GoogleFonts.inter(fontSize: 10, color: AppTheme.textMuted)),
        const SizedBox(height: 6),
        Text(value, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w800, color: color, height: 1)),
        const SizedBox(height: 2),
        Text(sub, style: GoogleFonts.inter(fontSize: 10, color: AppTheme.textMuted)),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final Widget child;
  final bool isDark;

  const _StatCard({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.bgSecondary : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppTheme.border : Colors.black.withOpacity(0.05)),
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)],
      ),
      child: child,
    );
  }
}
