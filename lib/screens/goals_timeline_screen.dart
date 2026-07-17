import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/goals_provider.dart';
import '../utils/app_colors.dart';
import 'add_goal_screen.dart';
import 'goal_details_screen.dart';

/// صفحة الخط الزمني للأهداف: تعرض جميع الأهداف مرتبة حسب موعد الإنجاز المتوقع
class GoalsTimelineScreen extends StatelessWidget {
  const GoalsTimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalsProvider>();
    final goals = provider.timelineSortedGoals;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddGoalScreen())),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('إضافة هدف جديد', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
        Expanded(
          child: goals.isEmpty
              ? const Center(child: Text('لا توجد أهداف بعد', style: TextStyle(color: AppColors.grey)))
              : Stack(
                  children: [
                    Positioned(right: 31, top: 20, bottom: 20, child: Container(width: 3, color: AppColors.primary.withOpacity(0.25))),
                    ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      itemCount: goals.length,
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        final timeHint = goal.isCompleted
                            ? 'مكتمل'
                            : goal.estimatedMonths == null
                                ? 'غير محدد'
                                : 'بعد ${goal.estimatedMonths} أشهر';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 26.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: goal.isCompleted ? AppColors.success : Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.primary, width: 3),
                                    ),
                                    child: goal.isCompleted ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                                  ),
                                  const SizedBox(height: 4),
                                  SizedBox(
                                    width: 60,
                                    child: Text(timeHint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppColors.grey)),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => GoalDetailsScreen(goalId: goal.id)),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(goal.icon, color: AppColors.primary, size: 26),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(goal.title,
                                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                                  ),
                                                  Text('${(goal.progress * 100).toInt()}%',
                                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              ClipRRect(
                                                borderRadius: BorderRadius.circular(10),
                                                child: LinearProgressIndicator(
                                                  value: goal.progress,
                                                  minHeight: 6,
                                                  backgroundColor: AppColors.lightGrey,
                                                  valueColor: AlwaysStoppedAnimation<Color>(
                                                    goal.isCompleted ? AppColors.success : AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
