// lib/screens/stats/stats_screen.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/checkin_model.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../utils/stress_colors.dart';
import '../../widgets/result/risk_badge.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int? _touchedPieIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<StatsProvider>();
      p.loadHistory(refresh: true);
      p.loadStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StatsProvider>();
    final checkins = provider.checkins;
    final last7 = provider.last7Days;
    final dist = provider.levelDistribution;
    final total = checkins.length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('My Stress Trends 📊')),
      body: provider.isLoading && checkins.isEmpty
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary))
          : RefreshIndicator(
              color: AppTheme.primary,
              onRefresh: () async {
                await provider.loadHistory(refresh: true);
                await provider.loadStats();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Summary cards ──────────────────────────────────────
                    Row(
                      children: [
                        _SummaryCard(
                          label: 'Total Check-ins',
                          value: total.toString(),
                          icon: Icons.check_circle_outline_rounded,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 10),
                        _SummaryCard(
                          label: 'Avg Score',
                          value: provider.averageScore.toStringAsFixed(1),
                          icon: Icons.show_chart_rounded,
                          color: StressColors.forScore(provider.averageScore),
                        ),
                        const SizedBox(width: 10),
                        _SummaryCard(
                          label: 'Most Common',
                          value: provider.mostCommonLevel,
                          icon: Icons.bar_chart_rounded,
                          color:
                              StressColors.forLevel(provider.mostCommonLevel),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Line chart ─────────────────────────────────────────
                    if (last7.isNotEmpty) ...[
                      Text('Last 7 Days',
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 12),
                      Container(
                        height: 220,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusCard),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: _buildLineChart(last7),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // ── Pie chart ──────────────────────────────────────────
                    if (total > 0) ...[
                      Text('Stress Distribution',
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusCard),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 200,
                              child: _buildPieChart(dist, total),
                            ),
                            const SizedBox(height: 16),
                            _PieLegend(dist: dist, total: total),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // ── Timeline ───────────────────────────────────────────
                    if (checkins.isNotEmpty) ...[
                      Text('Stress Level Timeline',
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 88,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: checkins.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (_, i) {
                            final c = checkins[i];
                            final color = StressColors.forLevel(
                                c.predictedStressLevel);
                            return Container(
                              width: 72,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10, horizontal: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.circular(12),
                                boxShadow: AppTheme.cardShadow,
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: color,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    DateFormatter.shortDate(
                                        c.checkedInAt),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    '${c.stressScore.toInt()}',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],

                    if (total == 0) _emptyState(context),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLineChart(List<CheckInModel> list) {
    final List<FlSpot> spots = list.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.stressScore);
    }).toList();

    final avgColor = StressColors.forScore(
      spots.map((s) => s.y).reduce((a, b) => a + b) / spots.length,
    );

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppTheme.divider,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: 25,
              getTitlesWidget: (v, _) => Text(
                v.toInt().toString(),
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: AppTheme.textSecondary),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= list.length) return const SizedBox();
                return Text(
                  DateFormatter.chartLabel(list[i].checkedInAt),
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: AppTheme.textSecondary),
                );
              },
            ),
          ),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: avgColor,
            barWidth: 3,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(
              show: true,
              color: avgColor.withOpacity(0.08),
            ),
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                radius: 5,
                color: StressColors.forScore(spot.y),
                strokeWidth: 2,
                strokeColor: Colors.white,
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            tooltipBgColor: AppTheme.textPrimary,
            getTooltipItems: (spots) => spots
                .map((s) => LineTooltipItem(
                      '${s.y.toInt()}',
                      const TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart(Map<String, int> dist, int total) {
    final sections = [
      PieChartSectionData(
        value: dist['Low']!.toDouble(),
        color: StressColors.low,
        title:
            dist['Low']! > 0 ? '${((dist['Low']! / total) * 100).toInt()}%' : '',
        radius: _touchedPieIndex == 0 ? 70 : 60,
        titleStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: dist['Moderate']!.toDouble(),
        color: StressColors.moderate,
        title: dist['Moderate']! > 0
            ? '${((dist['Moderate']! / total) * 100).toInt()}%'
            : '',
        radius: _touchedPieIndex == 1 ? 70 : 60,
        titleStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: dist['High']!.toDouble(),
        color: StressColors.high,
        title: dist['High']! > 0
            ? '${((dist['High']! / total) * 100).toInt()}%'
            : '',
        radius: _touchedPieIndex == 2 ? 70 : 60,
        titleStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    ];

    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 40,
        sectionsSpace: 3,
        pieTouchData: PieTouchData(
          touchCallback: (event, response) {
            setState(() {
              if (!event.isInterestedForInteractions ||
                  response == null ||
                  response.touchedSection == null) {
                _touchedPieIndex = null;
              } else {
                _touchedPieIndex =
                    response.touchedSection!.touchedSectionIndex;
              }
            });
          },
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(Icons.bar_chart_rounded,
                size: 80, color: AppTheme.textSecondary.withOpacity(0.3)),
            const SizedBox(height: 16),
            const Text(
              'No data yet',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Complete a check-in to see\nyour stress trends here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: AppTheme.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _PieLegend extends StatelessWidget {
  final Map<String, int> dist;
  final int total;
  const _PieLegend({required this.dist, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _LegendDot(
            color: StressColors.low,
            label: 'Low (${dist['Low']})'),
        const SizedBox(width: 16),
        _LegendDot(
            color: StressColors.moderate,
            label: 'Moderate (${dist['Moderate']})'),
        const SizedBox(width: 16),
        _LegendDot(
            color: StressColors.high,
            label: 'High (${dist['High']})'),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}