import 'dart:math';
import '../models/goal_model.dart';
import '../models/user_data_model.dart';

/// خوارزمية محاكاة الذكاء الاصطناعي:
/// - ترتب الأهداف حسب: الأولوية، ثم الأقرب للإنجاز، ثم أقل مبلغ متبقٍ.
/// - توزع مبلغ الادخار الشهري المتاح على الأهداف بحسب وزن الأولوية.
/// - تحسب المدة المتوقعة لكل هدف.
/// - تولّد رسالة توصية ذكية حسب حالة الأهداف الحالية.
class RecommendationService {
  /// يرتب الأهداف غير المكتملة حسب الأولوية ثم نسبة الإنجاز ثم أقل متبقٍ
  static List<GoalModel> sortGoals(List<GoalModel> goals) {
    final list = goals.where((g) => !g.isCompleted).toList();
    list.sort((a, b) {
      final byPriority = b.priority.weight.compareTo(a.priority.weight);
      if (byPriority != 0) return byPriority;
      final byProgress = b.progress.compareTo(a.progress); // الأقرب للإنجاز أولاً
      if (byProgress != 0) return byProgress;
      return a.remainingAmount.compareTo(b.remainingAmount); // أقل مبلغ متبقٍ
    });
    return list;
  }

  /// يوزع المبلغ الشهري المتاح على الأهداف حسب وزن الأولوية، ويحدّث
  /// monthlyAllocation و estimatedMonths لكل هدف مباشرة.
  static void distributeSavings({
    required List<GoalModel> goals,
    required double availableMonthlySavings,
  }) {
    final active = sortGoals(goals);

    // الأهداف المكتملة لا تحتاج توزيع
    for (final g in goals) {
      if (g.isCompleted) {
        g.monthlyAllocation = 0;
        g.estimatedMonths = 0;
      }
    }

    if (active.isEmpty || availableMonthlySavings <= 0) {
      for (final g in active) {
        g.monthlyAllocation = 0;
        g.estimatedMonths = null;
      }
      return;
    }

    final totalWeight = active.fold<int>(0, (sum, g) => sum + g.priority.weight);

    for (final g in active) {
      final share = (g.priority.weight / totalWeight) * availableMonthlySavings;
      g.monthlyAllocation = double.parse(share.toStringAsFixed(2));
      g.estimatedMonths = g.monthlyAllocation > 0
          ? (g.remainingAmount / g.monthlyAllocation).ceil()
          : null;
    }
  }

  /// يولّد رسالة توصية ذكية واحدة حسب الحالة الحالية للأهداف والبيانات المالية
  static String generateRecommendation({
    required List<GoalModel> goals,
    required UserDataModel userData,
  }) {
    if (goals.isEmpty) {
      return 'ابدأ بإضافة هدفك المالي الأول لنساعدك على التخطيط له.';
    }

    final active = goals.where((g) => !g.isCompleted).toList();

    if (userData.availableMonthlySavings <= 0) {
      return 'مصاريفك الشهرية تساوي أو تتجاوز دخلك، حاول تقليل المصروفات لتتمكن من الادخار نحو أهدافك.';
    }

    if (active.isEmpty) {
      return 'أحسنت! لقد أكملت جميع أهدافك الحالية، أضف هدفاً جديداً لمواصلة رحلة الادخار.';
    }

    // هدف اقترب جداً من الإنجاز (80% فأكثر)
    final almostDone = active.where((g) => g.progress >= 0.8).toList();
    if (almostDone.isNotEmpty) {
      final g = almostDone.first;
      return 'أكملت ${(g.progress * 100).toInt()}% من هدف "${g.title}"، استمر ولن يتبقى الكثير لتحقيقه.';
    }

    // أقرب هدف من حيث المدة المتوقعة
    final withEstimate = active.where((g) => g.estimatedMonths != null).toList();
    if (withEstimate.isNotEmpty) {
      withEstimate.sort((a, b) => a.estimatedMonths!.compareTo(b.estimatedMonths!));
      final nearest = withEstimate.first;
      if (nearest.estimatedMonths! <= 3) {
        return 'يمكنك إنهاء هدف "${nearest.title}" خلال ${nearest.estimatedMonths} أشهر تقريباً بمعدل ادخارك الحالي.';
      }
    }

    // اقتراح تقليل المصروفات لتسريع الأهداف
    if (userData.monthlyExpenses > 0) {
      final suggestedCut = max(100, (userData.monthlyExpenses * 0.1).round());
      return 'تقليل المصروفات بمقدار ${suggestedCut.round()} ريال شهرياً سيسرّع تحقيق أهدافك بشكل ملحوظ.';
    }

    // اقتراح رفع أولوية هدف بعيد المدى
    final farthest = active.reduce(
      (a, b) => (a.estimatedMonths ?? 999) > (b.estimatedMonths ?? 999) ? a : b,
    );
    if (farthest.priority != GoalPriority.high) {
      return 'ننصح برفع أولوية هدف "${farthest.title}" لتحقيقه في وقت أسرع.';
    }

    return 'استمر في متابعة أهدافك بانتظام، توزيع الادخار الحالي متوازن ومناسب لخططك.';
  }
}
