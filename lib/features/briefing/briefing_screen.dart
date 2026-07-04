import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/confidence_badge.dart';
import '../../data/services/user_prefs.dart';
import '../../data/services/gemini_service.dart';

class BriefingScreen extends StatefulWidget {
  const BriefingScreen({super.key});

  @override
  State<BriefingScreen> createState() => _BriefingScreenState();
}

class _BriefingScreenState extends State<BriefingScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerCtrl;
  late AnimationController _cardsCtrl;
  List<Animation<Offset>> _cardSlides = [];
  List<Animation<double>> _cardFades = [];
  List<Map<String, dynamic>> _predictions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _headerCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800),
    )..forward();

    _cardsCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400),
    );

    _loadPredictions();
  }

  Future<void> _loadPredictions() async {
    final preds = await GeminiService.generateMorningBriefing();
    
    if (!mounted) return;
    
    setState(() {
      _predictions = preds;
      _isLoading = false;
      
      _cardSlides = List.generate(preds.length, (i) {
        final start = 0.3 + i * 0.08;
        final end   = start + 0.25;
        return Tween<Offset>(begin: const Offset(-0.3, 0), end: Offset.zero)
            .animate(CurvedAnimation(
              parent: _cardsCtrl,
              curve: Interval(start.clamp(0.0, 1.0), end.clamp(0.0, 1.0),
                  curve: Curves.easeOutCubic),
            ));
      });

      _cardFades = List.generate(preds.length, (i) {
        final start = 0.3 + i * 0.08;
        return Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
          parent: _cardsCtrl,
          curve: Interval(start.clamp(0.0, 1.0), (start + 0.2).clamp(0.0, 1.0),
              curve: Curves.easeOut),
        ));
      });
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _cardsCtrl.forward();
    });
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _cardsCtrl.dispose();
    super.dispose();
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    if (h < 21) return 'Good Evening';
    return 'Good Night';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.bgPrimary,
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.violet),
        ),
      );
    }
    
    final predictions = _predictions;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.6, -0.6),
            radius: 1.4,
            colors: [Color(0x206C63FF), AppTheme.bgPrimary],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // AI Label
                FadeTransition(
                  opacity: CurvedAnimation(parent: _headerCtrl, curve: const Interval(0, 0.4)),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.violet.withOpacity(0.15),
                        borderRadius: AppTheme.radiusPill,
                        border: Border.all(color: AppTheme.violet.withOpacity(0.3)),
                      ),
                      child: Text('✨ Horizon AI  ·  Morning Briefing',
                        style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700,
                            color: AppTheme.violet, letterSpacing: 0.06)),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Greeting
                FadeTransition(
                  opacity: CurvedAnimation(parent: _headerCtrl, curve: const Interval(0.2, 0.6)),
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
                        .animate(CurvedAnimation(parent: _headerCtrl, curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('$_greeting,', style: GoogleFonts.outfit(fontSize: 16, color: AppTheme.textSecondary)),
                      ShaderMask(
                        shaderCallback: (b) => AppTheme.gradMulti.createShader(b),
                        child: Text('${UserPrefs.userName}! 👋',
                            style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                      ),
                      Text(_dateString, style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textMuted)),
                    ]),
                  ),
                ),

                const SizedBox(height: 24),

                // Daily Score
                FadeTransition(
                  opacity: CurvedAnimation(parent: _headerCtrl, curve: const Interval(0.4, 0.8)),
                  child: GlassCard(
                    padding: const EdgeInsets.all(18),
                    child: Row(children: [
                      ShaderMask(
                        shaderCallback: (b) => AppTheme.gradMulti.createShader(b),
                        child: Text('92',
                          style: GoogleFonts.outfit(fontSize: 52, fontWeight: FontWeight.w900, color: Colors.white, height: 1)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text("Today's Readiness Score", style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text('Out of 100  ·  AI computed', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textMuted)),
                        ]),
                      ),
                    ]),
                  ),
                ),

                const SizedBox(height: 8),

                // Urgent exam banner
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  borderColor: AppTheme.coral.withOpacity(0.3),
                  child: Row(children: [
                    const Text('⚠️', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text('${UserPrefs.nextExamName} exam soon — focus today!',
                      style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.coral)),
                  ]),
                ),

                const SizedBox(height: 16),

                // Predictions
                Text("Today's Predictions", style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700,
                    color: AppTheme.textMuted, letterSpacing: 0.05)),
                const SizedBox(height: 10),

                ...predictions.asMap().entries.map((entry) {
                  final i = entry.key;
                  final p = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SlideTransition(
                      position: _cardSlides[i],
                      child: FadeTransition(
                        opacity: _cardFades[i],
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(children: [
                            Text(p['icon'] as String, style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 14),
                            Expanded(child: Text(p['text'] as String,
                              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500))),
                            ConfidenceBadge(value: p['confidence'] as int),
                          ]),
                        ),
                      ),
                    ),
                  );
                }).toList(),

                const SizedBox(height: 24),

                // CTA
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.go('/dashboard'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const RoundedRectangleBorder(borderRadius: AppTheme.radiusPill),
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: AppTheme.gradViolet,
                        borderRadius: AppTheme.radiusPill,
                        boxShadow: [BoxShadow(color: AppTheme.violet.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 4))],
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        alignment: Alignment.center,
                        child: Text('🚀  Start Your Day',
                          style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/dashboard'),
                    child: Text('Skip', style: GoogleFonts.inter(color: AppTheme.textMuted, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _dateString {
    final now = DateTime.now();
    const days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }
}
