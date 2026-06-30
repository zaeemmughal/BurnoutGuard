// lib/widgets/result/risk_badge.dart
import 'package:flutter/material.dart';
import '../../utils/stress_colors.dart';

class RiskBadge extends StatelessWidget {
  final String level; // 'Low' | 'Moderate' | 'High'
  final double fontSize;

  const RiskBadge({super.key, required this.level, this.fontSize = 13});

  String get _label => '${level.toUpperCase()} RISK';

  @override
  Widget build(BuildContext context) {
    final color = StressColors.forLevel(level);
    final lightColor = StressColors.lightForLevel(level);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: lightColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
