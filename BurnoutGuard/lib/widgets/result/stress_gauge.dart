// lib/widgets/result/stress_gauge.dart
import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../utils/stress_colors.dart';

class StressGauge extends StatelessWidget {
  final double score; // 0–100
  final bool animate;
  final double radius;

  const StressGauge({
    super.key,
    required this.score,
    this.animate = true,
    this.radius = 120,
  });

  @override
  Widget build(BuildContext context) {
    final color = StressColors.forScore(score);
    final percent = (score / 100).clamp(0.0, 1.0);

    return CircularPercentIndicator(
      radius: radius,
      lineWidth: 14,
      percent: percent,
      animation: animate,
      animationDuration: 1200,
      animateFromLastPercent: true,
      backgroundColor: color.withOpacity(0.12),
      progressColor: color,
      circularStrokeCap: CircularStrokeCap.round,
      center: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            score.toInt().toString(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: radius * 0.3,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            'Stress Score',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: radius * 0.1,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF9094A6),
            ),
          ),
          Text(
            '/ 100',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: radius * 0.095,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF9094A6),
            ),
          ),
        ],
      ),
    );
  }
}
