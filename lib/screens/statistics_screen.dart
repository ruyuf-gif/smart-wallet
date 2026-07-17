import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/goals_provider.dart';
import '../utils/app_colors.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalsProvider>();
    final goals = provider.goals;

    final pieColors = [
      AppColors.primary,
      AppColors.success,
      AppColors.warning,
      AppColors.danger,
      AppColors.primaryLight,
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('الإحصائيات'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: goals.isEmpty
          ? const Center(child: Text('أضف أهدافاً لعرض الإحصائيات', style: TextStyle(color: AppColors.grey)))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text('توزيع القيمة المطلوبة بين الأهداف', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        for (int i = 0; i < goals.length; i++)
                          PieChartSectionData(
                            value: goals[i].targetAmount <= 0 ? 1 : goals[i].targetAmount,
                            title: goals[i].title,
                            titleStyle: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                            color: pieColors[i % pieColors.length],
                            radius: 80,
                          ),
                      ],
                      sectionsSpace: 2,
                      centerSpaceRadius: 30,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const Text('نسب الإنجاز لكل هدف', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: BarChart(
                    BarChartData(
                      maxY: 100,
                      barGroups: [
                        for (int i = 0; i < goals.length; i++)
                          BarChartGroupData(x: i, barRods: [
                            BarChartRodData(
                              toY: goals[i].progress * 100,
                              color: AppColors.primary,
                              width: 18,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ]),
                      ],
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= goals.length) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(goals[idx].title.length > 6 ? '${goals[idx].title.substring(0, 6)}…' : goals[idx].title,
                                    style: const TextStyle(fontSize: 9)),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      borderData: FlBorderData(show: false),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const Text('مؤشرات الإنجاز', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: goals
                      .map((g) => Column(
                            children: [
                              SizedBox(
                                width: 70,
                                height: 70,
                                child: CircularProgressIndicator(
                                  value: g.progress,
                                  strokeWidth: 7,
                                  backgroundColor: AppColors.lightGrey,
                                  valueColor: AlwaysStoppedAnimation<Color>(g.isCompleted ? AppColors.success : AppColors.primary),
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                width: 80,
                                child: Text(g.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
                              ),
                            ],
                          ))
                      .toList(),
                ),
              ],
            ),
    );
  }
}
