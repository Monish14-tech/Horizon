import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/finance_model.dart';
import '../../data/services/user_prefs.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final _box = Hive.box<FinanceModel>('finances_v2');

  // Returns the budget period start date based on type
  DateTime _periodStart() {
    final now = DateTime.now();
    final type = UserPrefs.budgetType;
    switch (type) {
      case 'daily':
        return DateTime(now.year, now.month, now.day);
      case 'monthly':
        return DateTime(now.year, now.month, 1);
      case 'custom':
        final days = UserPrefs.customBudgetDays;
        return now.subtract(Duration(days: days));
      case 'weekly':
      default:
        return now.subtract(Duration(days: now.weekday - 1));
    }
  }

  String _periodLabel() {
    switch (UserPrefs.budgetType) {
      case 'daily': return 'Today';
      case 'monthly': return 'This Month';
      case 'custom': return 'Last ${UserPrefs.customBudgetDays} Days';
      default: return 'This Week';
    }
  }

  void _addExpense() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add Expense', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: titleCtrl,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'What did you spend on?'),
            style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: amountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Amount', prefixText: '₹ '),
            style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.amber, foregroundColor: Colors.black),
            onPressed: () {
              final title = titleCtrl.text.trim();
              final amount = double.tryParse(amountCtrl.text.trim());
              if (title.isNotEmpty && amount != null && amount > 0) {
                final e = FinanceModel(id: const Uuid().v4(), title: title, amount: amount, date: DateTime.now());
                _box.put(e.id, e);
              }
              Navigator.of(dialogCtx).pop();
            },
            child: Text('Add', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _editBudget() {
    final amountCtrl = TextEditingController(text: UserPrefs.weeklyBudget.toString());
    final customDaysCtrl = TextEditingController(text: UserPrefs.customBudgetDays.toString());
    String selectedType = UserPrefs.budgetType;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Budget Settings', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            // Budget type selector
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppTheme.amber.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.amber.withOpacity(0.3)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedType,
                  isExpanded: true,
                  dropdownColor: Theme.of(context).colorScheme.surface,
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Daily Budget')),
                    DropdownMenuItem(value: 'weekly', child: Text('Weekly Budget')),
                    DropdownMenuItem(value: 'monthly', child: Text('Monthly Budget')),
                    DropdownMenuItem(value: 'custom', child: Text('Custom Period')),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedType = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Budget Amount', prefixText: '₹ '),
              style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
            if (selectedType == 'custom') ...[
              const SizedBox(height: 12),
              TextField(
                controller: customDaysCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Period (days)', suffixText: 'days'),
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'Remaining balance automatically rolls over to the next period.',
              style: GoogleFonts.inter(fontSize: 11, color: AppTheme.green),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.amber, foregroundColor: Colors.black),
              onPressed: () async {
                final val = int.tryParse(amountCtrl.text.trim());
                if (val != null && val > 0) {
                  await UserPrefs.setWeeklyBudget(val);
                  await UserPrefs.setBudgetType(selectedType);
                  if (selectedType == 'custom') {
                    final days = int.tryParse(customDaysCtrl.text.trim()) ?? 7;
                    await UserPrefs.setCustomBudgetDays(days);
                  }
                  if (mounted) setState(() {});
                }
                Navigator.of(dialogCtx).pop();
              },
              child: Text('Save', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF111828);
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'expense_fab',
        onPressed: _addExpense,
        backgroundColor: AppTheme.amber,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: Text('Add Expense', style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Finances', style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w800, color: textColor)),
                  Text('Track your spending', style: GoogleFonts.inter(fontSize: 13, color: subColor)),
                ]),
                GestureDetector(
                  onTap: _editBudget,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.amber.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.amber.withOpacity(0.3)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.tune_rounded, size: 16, color: AppTheme.amber),
                      const SizedBox(width: 6),
                      Text('Budget', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.amber)),
                    ]),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: _box.listenable(),
              builder: (_, Box<FinanceModel> box, __) {
                final periodStart = _periodStart();
                final allExpenses = box.values
                    .where((e) => e.date.isAfter(periodStart))
                    .toList()
                  ..sort((a, b) => b.date.compareTo(a.date));

                final totalSpent = allExpenses.fold(0.0, (s, e) => s + e.amount);
                final budget = UserPrefs.weeklyBudget.toDouble();
                final pct = budget > 0 ? (totalSpent / budget).clamp(0.0, 1.0) : 0.0;
                final remaining = budget - totalSpent;
                final barColor = pct > 0.9 ? AppTheme.coral : AppTheme.amber;

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  children: [
                    // Budget Overview
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.bgSecondary : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: isDark ? AppTheme.border : Colors.black.withOpacity(0.06)),
                        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16)],
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text(_periodLabel(), style: GoogleFonts.outfit(fontSize: 14, color: subColor, fontWeight: FontWeight.w600)),
                          GestureDetector(
                            onTap: _editBudget,
                            child: Row(children: [
                              Text('₹${budget.toStringAsFixed(0)} ${UserPrefs.budgetType}',
                                  style: GoogleFonts.inter(fontSize: 13, color: AppTheme.amber, fontWeight: FontWeight.w600)),
                              const SizedBox(width: 4),
                              const Icon(Icons.edit, size: 12, color: AppTheme.amber),
                            ]),
                          ),
                        ]),
                        const SizedBox(height: 16),
                        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('₹${totalSpent.toStringAsFixed(0)}',
                              style: GoogleFonts.outfit(fontSize: 40, fontWeight: FontWeight.w900, color: barColor, height: 1)),
                          Text('  spent', style: GoogleFonts.inter(fontSize: 13, color: subColor)),
                        ]),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: LinearProgressIndicator(
                            value: pct, minHeight: 8,
                            backgroundColor: isDark ? Colors.white.withOpacity(0.07) : Colors.black.withOpacity(0.06),
                            valueColor: AlwaysStoppedAnimation(barColor),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text('${(pct * 100).toInt()}% used',
                              style: GoogleFonts.inter(fontSize: 12, color: subColor)),
                          Text(
                            remaining >= 0
                                ? '₹${remaining.toStringAsFixed(0)} left'
                                : '₹${(-remaining).toStringAsFixed(0)} over budget',
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600,
                                color: remaining >= 0 ? AppTheme.green : AppTheme.coral),
                          ),
                        ]),
                      ]),
                    ),

                    const SizedBox(height: 20),

                    Row(children: [
                      Text('Transactions',
                          style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700, color: textColor)),
                      const Spacer(),
                      Text('${_periodLabel()} · ${allExpenses.length}',
                          style: GoogleFonts.inter(fontSize: 12, color: subColor)),
                    ]),
                    const SizedBox(height: 12),

                    if (allExpenses.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: Center(child: Column(children: [
                          const Text('💸', style: TextStyle(fontSize: 40)),
                          const SizedBox(height: 10),
                          Text('No expenses yet', style: GoogleFonts.inter(color: subColor)),
                        ])),
                      )
                    else
                      ...allExpenses.map((e) => _ExpenseTile(
                        expense: e, isDark: isDark,
                        onDelete: () => _box.delete(e.id),
                      )),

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

class _ExpenseTile extends StatelessWidget {
  final FinanceModel expense;
  final bool isDark;
  final VoidCallback onDelete;

  const _ExpenseTile({required this.expense, required this.isDark, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? Colors.white : const Color(0xFF111828);
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.bgSecondary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? AppTheme.border : Colors.black.withOpacity(0.06)),
          boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppTheme.amber.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.receipt_long_rounded, color: AppTheme.amber, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(expense.title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: titleColor)),
            Text(DateFormat('EEE, d MMM · h:mm a').format(expense.date),
                style: GoogleFonts.inter(fontSize: 11, color: subColor)),
          ])),
          Text('₹${expense.amount.toStringAsFixed(0)}',
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.coral)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: AppTheme.coral.withOpacity(0.10), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.delete_outline_rounded, size: 16, color: AppTheme.coral),
            ),
          ),
        ]),
      ),
    );
  }
}
