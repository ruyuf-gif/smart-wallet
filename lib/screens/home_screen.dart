import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/goals_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/goal_card.dart';
import 'add_goal_screen.dart';
import 'goal_details_screen.dart';
import 'user_profile_screen.dart';
import 'statistics_screen.dart';
import 'welcome_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GoalsProvider>();
    final lastGoal = provider.lastAddedGoal;

    return RefreshIndicator(
      onRefresh: provider.init,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
  alignment: Alignment.centerLeft,
  child: IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const WelcomeScreen(),
        ),
      );
    },
  ),
),

const SizedBox(height: 10),
          // بطاقة ترحيب
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Icons.waving_hand, color: Colors.amber, size: 30),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('مرحباً بك، لننجز أهدافك المالية معاً!',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  icon: const Icon(Icons.pie_chart, color: Colors.white),
                  tooltip: 'الإحصائيات',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const StatisticsScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // إحصائيات سريعة
          Row(
            children: [
              Expanded(child: _StatCard(title: 'عدد الأهداف', value: '${provider.totalGoalsCount}', icon: Icons.flag)),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  title: 'إجمالي الأهداف',
                  value: '${provider.totalTargetAmount.toStringAsFixed(0)} ريال',
                  icon: Icons.savings,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
            ),
            child: Row(
              children: [
                const Icon(Icons.trending_up, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                const Text('إجمالي المدخر', style: TextStyle(fontSize: 12, color: AppColors.grey)),
                const Spacer(),
                Text('${provider.totalSavedAmount.toStringAsFixed(0)} ريال',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // بطاقة التوصية المقترحة
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.success.withOpacity(0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb, color: AppColors.success),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('التوصية المقترحة',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.success)),
                      const SizedBox(height: 4),
                      Text(provider.recommendation, style: const TextStyle(fontSize: 13, height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // بيانات المستخدم المالية
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            color: AppColors.lightGrey,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: const Icon(Icons.account_balance_wallet, color: AppColors.primary),
              title: const Text('بياناتك المالية', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  'المتاح للادخار شهرياً: ${provider.userData.availableMonthlySavings.toStringAsFixed(0)} ريال'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UserProfileScreen()),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // آخر هدف تم إضافته
          if (lastGoal != null) ...[
            const Text('آخر هدف تم إضافته', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            GoalCard(
              goal: lastGoal,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => GoalDetailsScreen(goalId: lastGoal.id)),
              ),
            ),
            const SizedBox(height: 10),
          ],

          // زر إنشاء هدف جديد
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddGoalScreen()),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('إنشاء هدف جديد', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),

          const Text('قائمة الأهداف الحالية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 10),
          if (provider.goals.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(child: Text('لا توجد أهداف بعد، أضف هدفك الأول!', style: TextStyle(color: AppColors.grey))),
            )
          else
            ...provider.goals.map(
              (g) => GoalCard(
                goal: g,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => GoalDetailsScreen(goalId: g.id)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({required this.title, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary)),
          const SizedBox(height: 2),
          Text(title, style: const TextStyle(fontSize: 11, color: AppColors.grey)),
        ],
      ),
    );
  }
}
