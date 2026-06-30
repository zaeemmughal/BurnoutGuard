// lib/screens/history/checkin_detail_screen.dart
import 'package:flutter/material.dart';
import '../../models/checkin_model.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../utils/stress_colors.dart';
import '../../widgets/result/recommendation_card.dart';
import '../../widgets/result/risk_badge.dart';
import '../../widgets/result/stress_gauge.dart';

class CheckInDetailScreen extends StatelessWidget {
  const CheckInDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final checkin =
        ModalRoute.of(context)!.settings.arguments as CheckInModel;
    final levelColor = StressColors.forLevel(checkin.predictedStressLevel);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(DateFormatter.fullDate(checkin.checkedInAt)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Score card ─────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Column(
                children: [
                  Text(
                    DateFormatter.time(checkin.checkedInAt),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  StressGauge(score: checkin.stressScore, radius: 90),
                  const SizedBox(height: 16),
                  RiskBadge(level: checkin.predictedStressLevel),
                  const SizedBox(height: 12),
                  if (checkin.riskMessage.isNotEmpty)
                    Text(
                      checkin.riskMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Probability row ────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  _ProbColumn(
                      label: 'Low',
                      value: checkin.lowProbability,
                      color: StressColors.low),
                  _ProbColumn(
                      label: 'Moderate',
                      value: checkin.moderateProbability,
                      color: StressColors.moderate),
                  _ProbColumn(
                      label: 'High',
                      value: checkin.highProbability,
                      color: StressColors.high),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Recommendations ────────────────────────────────────────────
            if (checkin.recommendations.isNotEmpty) ...[
              Text('💡 Recommendations',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              ...checkin.recommendations.asMap().entries.map(
                    (e) => RecommendationCard(
                      text: e.value,
                      index: e.key,
                      color: levelColor,
                    ),
                  ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProbColumn extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _ProbColumn(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '${(value * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
