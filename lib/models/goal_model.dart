import 'package:flutter/material.dart';

/// أولوية الهدف
enum GoalPriority { low, medium, high }

extension GoalPriorityX on GoalPriority {
  String get label {
    switch (this) {
      case GoalPriority.low:
        return 'منخفضة';
      case GoalPriority.medium:
        return 'متوسطة';
      case GoalPriority.high:
        return 'مرتفعة';
    }
  }

  /// وزن الأولوية المستخدم في توزيع مبلغ الادخار الشهري
  int get weight {
    switch (this) {
      case GoalPriority.low:
        return 1;
      case GoalPriority.medium:
        return 2;
      case GoalPriority.high:
        return 3;
    }
  }

  static GoalPriority fromLabel(String label) {
    switch (label) {
      case 'مرتفعة':
        return GoalPriority.high;
      case 'متوسطة':
        return GoalPriority.medium;
      default:
        return GoalPriority.low;
    }
  }
}

/// نموذج بيانات الهدف المالي
class GoalModel {
  final String id;
  String title;
  String description;
  double targetAmount;
  double savedAmount;
  GoalPriority priority;
  DateTime? targetDate;
  final DateTime createdAt;

  // قيم محسوبة تلقائياً بواسطة GoalsProvider بعد كل عملية إعادة حساب
  double monthlyAllocation;
  int? estimatedMonths;

  GoalModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.targetAmount,
    this.savedAmount = 0,
    this.priority = GoalPriority.medium,
    this.targetDate,
    DateTime? createdAt,
    this.monthlyAllocation = 0,
    this.estimatedMonths,
  }) : createdAt = createdAt ?? DateTime.now();

  double get remainingAmount =>
      (targetAmount - savedAmount).clamp(0, double.infinity);

  double get progress =>
      targetAmount <= 0 ? 0 : (savedAmount / targetAmount).clamp(0, 1);

  bool get isCompleted => savedAmount >= targetAmount && targetAmount > 0;

  /// أيقونة مناسبة يتم اختيارها بحسب اسم الهدف (محاكاة بسيطة للذكاء)
  IconData get icon {
    final t = title.trim();
    if (t.contains('جوال') || t.contains('موبايل')) return Icons.phone_android;
    if (t.contains('سيار')) return Icons.directions_car;
    if (t.contains('سفر') || t.contains('رحل')) return Icons.flight;
    if (t.contains('زواج')) return Icons.favorite;
    if (t.contains('تعليم') || t.contains('دورة') || t.contains('دراس')) {
      return Icons.school;
    }
    if (t.contains('لابتوب') || t.contains('كمبيوتر')) return Icons.laptop;
    if (t.contains('بيت') || t.contains('منزل') || t.contains('شقة')) {
      return Icons.home;
    }
    return Icons.flag;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'priority': priority.name,
        'targetDate': targetDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    return GoalModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      targetAmount: (json['targetAmount'] as num).toDouble(),
      savedAmount: (json['savedAmount'] as num).toDouble(),
      priority: GoalPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => GoalPriority.medium,
      ),
      targetDate: json['targetDate'] != null
          ? DateTime.tryParse(json['targetDate'] as String)
          : null,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
