import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../data/services/user_prefs.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _currentPage = 0;

  final _nameCtrl = TextEditingController();
  final _examCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController(text: '2000');

  String _selectedGoal = 'Stay productive';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));

  final _goals = [
    {'icon': '🚀', 'text': 'Stay productive'},
    {'icon': '💰', 'text': 'Save money'},
    {'icon': '📚', 'text': 'Acing my exams'},
    {'icon': '🧘', 'text': 'Better work-life balance'}
  ];

  void _nextPage() {
    if (_currentPage == 0 && _nameCtrl.text.trim().isEmpty) {
      _showError('Please enter your name');
      return;
    }
    if (_currentPage == 2 && _examCtrl.text.trim().isEmpty) {
      _showError('Please enter an exam name');
      return;
    }
    if (_currentPage == 3 && int.tryParse(_budgetCtrl.text.trim()) == null) {
      _showError('Please enter a valid budget');
      return;
    }

    if (_currentPage < 4) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _finish();
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.inter()),
      backgroundColor: AppTheme.coral,
      duration: const Duration(seconds: 2),
    ));
  }

  Future<void> _finish() async {
    await UserPrefs.setUserName(_nameCtrl.text.trim());
    await UserPrefs.setPrimaryGoal(_selectedGoal);
    await UserPrefs.setNextExamName(_examCtrl.text.trim());
    await UserPrefs.setNextExamDate(_selectedDate);
    await UserPrefs.setWeeklyBudget(int.parse(_budgetCtrl.text.trim()));
    await UserPrefs.setHasCompletedOnboarding(true);

    if (mounted) {
      context.go('/briefing');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: List.generate(5, (index) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 4,
                      decoration: BoxDecoration(
                        color: index <= _currentPage ? AppTheme.violet : AppTheme.bgTertiary,
                        borderRadius: AppTheme.radiusPill,
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _buildNamePage(),
                  _buildGoalPage(),
                  _buildExamPage(),
                  _buildFinancePage(),
                  _buildDonePage(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.violet,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    _currentPage == 4 ? "Let's Go!" : 'Continue',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNamePage() {
    return _pageWrapper(
      'Welcome to Horizon AI',
      "Let's get to know you. What's your name?",
      TextField(
        controller: _nameCtrl,
        style: GoogleFonts.outfit(fontSize: 24, color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: 'Your name',
          hintStyle: GoogleFonts.outfit(color: AppTheme.textMuted),
          filled: true,
          fillColor: AppTheme.bgSecondary,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

  Widget _buildGoalPage() {
    return _pageWrapper(
      'Your Focus',
      "What is your primary goal right now?",
      Column(
        children: _goals.map((g) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () => setState(() => _selectedGoal = g['text']!),
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              borderColor: _selectedGoal == g['text'] ? AppTheme.violet : null,
              child: Row(
                children: [
                  Text(g['icon']!, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 16),
                  Text(g['text']!, style: GoogleFonts.inter(fontSize: 16, color: AppTheme.textPrimary)),
                ],
              ),
            ),
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildExamPage() {
    return _pageWrapper(
      'Study Tracker',
      "What's your next big exam?",
      Column(
        children: [
          TextField(
            controller: _examCtrl,
            style: GoogleFonts.outfit(fontSize: 18, color: AppTheme.textPrimary),
            decoration: InputDecoration(
              hintText: 'e.g. Java Programming',
              filled: true,
              fillColor: AppTheme.bgSecondary,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            tileColor: AppTheme.bgSecondary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Exam Date', style: GoogleFonts.inter(color: AppTheme.textSecondary)),
            trailing: Text(
              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.violet),
            ),
            onTap: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (d != null) setState(() => _selectedDate = d);
            },
          )
        ],
      ),
    );
  }

  Widget _buildFinancePage() {
    return _pageWrapper(
      'Finances',
      "What is your weekly spending budget? (₹)",
      TextField(
        controller: _budgetCtrl,
        keyboardType: TextInputType.number,
        style: GoogleFonts.outfit(fontSize: 32, color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          prefixText: '₹ ',
          prefixStyle: GoogleFonts.outfit(fontSize: 32, color: AppTheme.textMuted),
          filled: true,
          fillColor: AppTheme.bgSecondary,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.all(20),
        ),
      ),
    );
  }

  Widget _buildDonePage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.violet.withOpacity(0.1),
            ),
            child: const Text('✨', style: TextStyle(fontSize: 64)),
          ),
          const SizedBox(height: 32),
          Text("You're all set!", style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(
            "Horizon AI is ready to organize your day.",
            style: GoogleFonts.inter(fontSize: 16, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _pageWrapper(String title, String subtitle, Widget child) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(title, style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text(subtitle, style: GoogleFonts.inter(fontSize: 16, color: AppTheme.textSecondary)),
          const SizedBox(height: 48),
          child,
        ],
      ),
    );
  }
}
