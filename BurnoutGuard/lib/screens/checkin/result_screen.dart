// lib/screens/checkin/result_screen.dart
import 'package:flutter/material.dart';
import '../../models/prediction_model.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../utils/stress_colors.dart';
import '../../widgets/result/recommendation_card.dart';
import '../../widgets/result/risk_badge.dart';
import '../../widgets/result/stress_gauge.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prediction =
        ModalRoute.of(context)!.settings.arguments as PredictionModel;
    final levelColor = StressColors.forLevel(prediction.predictedStressLevel);
    final lightColor =
        StressColors.lightForLevel(prediction.predictedStressLevel);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // ── Colored app bar ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 400,
            floating: false,
            pinned: true,
            backgroundColor: levelColor,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: () =>
                  Navigator.pushReplacementNamed(context, '/home'),
            ),
            title: const Text(
              'Your Results',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [levelColor, levelColor.withOpacity(0.7)],
                  ),
                ),
                child: SafeArea(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    reverse: true,
                    child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Date/time
                      Text(
                        DateFormatter.listTile(prediction.checkedInAt),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Gauge
                      StressGauge(score: prediction.stressScore),
                      const SizedBox(height: 16),

                      // Badge
                      RiskBadge(level: prediction.predictedStressLevel),
                      const SizedBox(height: 12),

                      // Risk message
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          prediction.riskMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.9),
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Probability row ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                children: [
                  _ProbChip(
                      label: 'Low',
                      value: prediction.lowProbability,
                      color: StressColors.low),
                  _ProbChip(
                      label: 'Moderate',
                      value: prediction.moderateProbability,
                      color: StressColors.moderate),
                  _ProbChip(
                      label: 'High',
                      value: prediction.highProbability,
                      color: StressColors.high),
                ],
              ),
            ),
          ),

          // ── Recommendations ───────────────────────────────────────────────
          if (prediction.recommendations.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '💡 Recommendations',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => RecommendationCard(
                    text: prediction.recommendations[i],
                    index: i,
                    color: levelColor,
                  ),
                  childCount: prediction.recommendations.length,
                ),
              ),
            ),
          ],

          // ── Bottom buttons ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/home'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: levelColor,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusButton),
                      ),
                    ),
                    child: const Text(
                      'Save & View History',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushReplacementNamed(context, '/checkin'),
                    child: const Text(
                      'Check In Again',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        color: AppTheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProbChip extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _ProbChip(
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