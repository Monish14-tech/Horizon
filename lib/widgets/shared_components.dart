import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';

class ProgressOverview extends StatelessWidget {
  final String label;
  final double pct;
  final int done, total;
  final Color color;
  final bool isDark;

  const ProgressOverview({
    super.key,
    required this.label,
    required this.pct,
    required this.done,
    required this.total,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF111828);
    final subColor = isDark ? const Color(0x99FFFFFF) : const Color(0xFF555555);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.bgSecondary : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isDark ? AppTheme.border : Colors.black.withOpacity(0.07)),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05), blurRadius: 12)
              ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label,
              style: GoogleFonts.outfit(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textColor)),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(100)),
            child: Text('${(pct * 100).round()}%',
                style: GoogleFonts.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color)),
          ),
        ]),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            backgroundColor: isDark
                ? Colors.white.withOpacity(0.07)
                : Colors.black.withOpacity(0.06),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 8),
        Text('$done of $total completed',
            style:
                GoogleFonts.inter(fontSize: 12, color: subColor)),
      ]),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final bool isDark;
  const SectionHeader(this.title, this.isDark, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = isDark ? const Color(0x4DFFFFFF) : const Color(0xFF888888);
    return Text(title,
        style: GoogleFonts.outfit(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.5));
  }
}
