import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/goal_model.dart';
import '../providers/goals_provider.dart';
import '../utils/app_colors.dart';

/// صفحة التوصيات الذكية: تعرض التوصية المقترحة وتوزيع مبلغ الادخار الشهري
/// على الأهداف حسب الأولوية.
class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalsProvider>();
    final active = provider.goals.where((g) => !g.isCompleted).toList()
      ..sort((a, b) => b.priority.weight.compareTo(a.priority.weight));
    final totalMonthly = provider.userData.availableMonthlySavings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.psychology, color: Colors.white, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('التوصية المقترحة', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 6),
                    Text(provider.recommendation, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('توزيع مبلغ الادخار المقترح', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text('${totalMonthly.toStringAsFixed(0)} ريال / شهرياً', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        if (active.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 30),
            child: Center(child: Text('لا توجد أهداف نشطة لتوزيع الادخار عليها', style: TextStyle(color: AppColors.grey))),
          )
        else
          ...active.map((g) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
                ),
                child: Row(
                  children: [
                    Icon(g.icon, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text('أولوية ${g.priority.label}',
                              style: TextStyle(fontSize: 11, color: AppColors.priorityColor(g.priority.label))),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${g.monthlyAllocation.toStringAsFixed(0)} ريال',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                        Text(
                          totalMonthly > 0 ? '${((g.monthlyAllocation / totalMonthly) * 100).toStringAsFixed(0)}%' : '0%',
                          style: const TextStyle(fontSize: 11, color: AppColors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              )),
        const SizedBox(height: 10),
        if (active.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.lightGrey, borderRadius: BorderRadius.circular(14)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('إجمالي مبلغ الادخار الشهري', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${totalMonthly.toStringAsFixed(0)} ريال', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
          ),
      ],
    );
  }
}
