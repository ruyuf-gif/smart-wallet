import 'package:flutter/material.dart';

/// ألوان التطبيق الموحدة (أزرق كحلي + أبيض + أخضر للإنجاز)
class AppColors {
  static const Color primary = Color(0xff002d72); // كحلي
  static const Color primaryLight = Color(0xff0a4a9e);
  static const Color background = Color(0xfffcfbfa); // أبيض دافئ
  static const Color cardBackground = Colors.white;
  static const Color success = Color(0xff14a37f); // أخضر
  static const Color warning = Color(0xffdb8b2b); // برتقالي/تحذير للأولوية المتوسطة
  static const Color danger = Color(0xffd64545); // أحمر للأولوية المرتفعة
  static const Color grey = Color(0xff8a8f98);
  static const Color lightGrey = Color(0xffeef0f3);

  static Color priorityColor(String priority) {
    switch (priority) {
      case 'مرتفعة':
        return danger;
      case 'متوسطة':
        return warning;
      default:
        return success;
    }
  }
}
