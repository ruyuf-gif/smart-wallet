/// بيانات المستخدم المالية (الدخل، المصاريف، المدخرات الحالية)
class UserDataModel {
  double monthlyIncome;
  double monthlyExpenses;
  double currentSavings;

  UserDataModel({
    this.monthlyIncome = 0,
    this.monthlyExpenses = 0,
    this.currentSavings = 0,
  });

  /// الدخل المتبقي = الدخل - المصاريف، ويمثل الحد الأقصى الممكن ادخاره شهرياً
  double get availableMonthlySavings =>
      (monthlyIncome - monthlyExpenses).clamp(0, double.infinity);

  Map<String, dynamic> toJson() => {
        'monthlyIncome': monthlyIncome,
        'monthlyExpenses': monthlyExpenses,
        'currentSavings': currentSavings,
      };

  factory UserDataModel.fromJson(Map<String, dynamic> json) {
    return UserDataModel(
      monthlyIncome: (json['monthlyIncome'] as num?)?.toDouble() ?? 0,
      monthlyExpenses: (json['monthlyExpenses'] as num?)?.toDouble() ?? 0,
      currentSavings: (json['currentSavings'] as num?)?.toDouble() ?? 0,
    );
  }
}
