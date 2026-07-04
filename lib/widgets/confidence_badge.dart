import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';

/// Confidence badge — green/amber/red based on value
class ConfidenceBadge extends StatelessWidget {
  final int value;
  final bool small;

  const ConfidenceBadge({super.key, required this.value, this.small = false});

  Color get _color {
    if (value >= 85) return AppTheme.green;
    if (value >= 70) return AppTheme.amber;
    return AppTheme.coral;
  }

  Color get _bg {
    if (value >= 85) return AppTheme.green.withOpacity(0.12);
    if (value >= 70) return AppTheme.amber.withOpacity(0.12);
    return AppTheme.coral.withOpacity(0.12);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 6 : 9, vertical: small ? 2 : 3),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: AppTheme.radiusPill,
        border: Border.all(color: _color.withOpacity(0.25)),
      ),
      child: Text(
        '$value%',
        style: GoogleFonts.outfit(
          fontSize: small ? 10 : 11,
          fontWeight: FontWeight.w700,
          color: _color,
        ),
      ),
    );
  }
}
