import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

/// AI insight row at the bottom of every module card
class AiInsightRow extends StatelessWidget {
  final String text;

  const AiInsightRow({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(
            gradient: AppTheme.gradViolet,
            borderRadius: BorderRadius.circular(6),
            boxShadow: AppTheme.glowViolet,
          ),
          child: const Center(child: Text('✦', style: TextStyle(fontSize: 11, color: Colors.white))),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: GoogleFonts.inter(fontSize: 12, color: AppTheme.textSecondary, height: 1.5)),
        ),
      ],
    );
  }
}
