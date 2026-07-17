import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/goal_model.dart';
import '../models/user_data_model.dart';
import '../services/storage_service.dart';
import '../services/recommendation_service.dart';

/// مزوّد الحالة الرئيسي للتطبيق: يحمل الأهداف وبيانات المستخدم،
/// ويعيد حساب كل شيء تلقائياً (نسب الإنجاز، المدد، التوزيع، التوصية)
/// بعد أي إضافة أو تعديل أو حذف.
class GoalsProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final _uuid = const Uuid();

  List<GoalModel> _goals = [];
  UserDataModel _userData = UserDataModel();
  String _recommendation = '';
  bool _isLoading = true;

  List<GoalModel> get goals => List.unmodifiable(_goals);
  UserDataModel get userData => _userData;
  String get recommendation => _recommendation;
  bool get isLoading => _isLoading;

  // ------- مؤشرات إحصائية للصفحة الرئيسية -------
  int get totalGoalsCount => _goals.length;

  double get totalTargetAmount =>
      _goals.fold(0.0, (sum, g) => sum + g.targetAmount);

  double get totalSavedAmount =>
      _goals.fold(0.0, (sum, g) => sum + g.savedAmount);

  double get overallProgress => totalTargetAmount <= 0
      ? 0
      : (totalSavedAmount / totalTargetAmount).clamp(0, 1);

  GoalModel? get lastAddedGoal {
    if (_goals.isEmpty) return null;
    final sorted = List<GoalModel>.from(_goals)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.first;
  }

  List<GoalModel> get timelineSortedGoals {
    final list = List<GoalModel>.from(_goals);
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      final am = a.estimatedMonths ?? 9999;
      final bm = b.estimatedMonths ?? 9999;
      return am.compareTo(bm);
    });
    return list;
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    _goals = await _storage.loadGoals();
    _userData = await _storage.loadUserData();
    _recalculate();
    _isLoading = false;
    notifyListeners();
  }

  /// إعادة حساب جميع نسب الإنجاز والمدد والتوصيات وتوزيعات الادخار
  void _recalculate() {
    RecommendationService.distributeSavings(
      goals: _goals,
      availableMonthlySavings: _userData.availableMonthlySavings,
    );
    _recommendation = RecommendationService.generateRecommendation(
      goals: _goals,
      userData: _userData,
    );
  }

  Future<void> _persist() async {
    await _storage.saveGoals(_goals);
    await _storage.saveUserData(_userData);
  }

  Future<void> addGoal({
    required String title,
    String description = '',
    required double targetAmount,
    double savedAmount = 0,
    GoalPriority priority = GoalPriority.medium,
    DateTime? targetDate,
  }) async {
    final goal = GoalModel(
      id: _uuid.v4(),
      title: title,
      description: description,
      targetAmount: targetAmount,
      savedAmount: savedAmount,
      priority: priority,
      targetDate: targetDate,
    );
    _goals.add(goal);
    _recalculate();
    await _persist();
    notifyListeners();
  }

  Future<void> updateGoal(
    String id, {
    String? title,
    String? description,
    double? targetAmount,
    double? savedAmount,
    GoalPriority? priority,
    DateTime? targetDate,
  }) async {
    final index = _goals.indexWhere((g) => g.id == id);
    if (index == -1) return;
    final g = _goals[index];
    g.title = title ?? g.title;
    g.description = description ?? g.description;
    g.targetAmount = targetAmount ?? g.targetAmount;
    g.savedAmount = savedAmount ?? g.savedAmount;
    g.priority = priority ?? g.priority;
    g.targetDate = targetDate ?? g.targetDate;
    _recalculate();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteGoal(String id) async {
    _goals.removeWhere((g) => g.id == id);
    _recalculate();
    await _persist();
    notifyListeners();
  }

  Future<void> updateUserData({
    double? monthlyIncome,
    double? monthlyExpenses,
    double? currentSavings,
  }) async {
    _userData.monthlyIncome = monthlyIncome ?? _userData.monthlyIncome;
    _userData.monthlyExpenses = monthlyExpenses ?? _userData.monthlyExpenses;
    _userData.currentSavings = currentSavings ?? _userData.currentSavings;
    _recalculate();
    await _persist();
    notifyListeners();
  }

  GoalModel? goalById(String id) {
    try {
      return _goals.firstWhere((g) => g.id == id);
    } catch (_) {
      return null;
    }
  }
}
