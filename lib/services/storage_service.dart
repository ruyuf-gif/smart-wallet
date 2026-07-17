import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/goal_model.dart';
import '../models/user_data_model.dart';

/// خدمة التخزين المحلي — لا يوجد Backend ولا Firebase
/// تم تصميمها كطبقة منفصلة (Service Layer) بحيث يسهل مستقبلاً استبدالها
/// بخدمة Firebase أو API حقيقي دون تعديل بقية التطبيق.
class StorageService {
  static const _goalsKey = 'sw_goals';
  static const _userDataKey = 'sw_user_data';

  Future<List<GoalModel>> loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_goalsKey);
    if (raw == null || raw.isEmpty) return [];
    final List decoded = jsonDecode(raw) as List;
    return decoded
        .map((e) => GoalModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveGoals(List<GoalModel> goals) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(goals.map((g) => g.toJson()).toList());
    await prefs.setString(_goalsKey, raw);
  }

  Future<UserDataModel> loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userDataKey);
    if (raw == null || raw.isEmpty) return UserDataModel();
    return UserDataModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveUserData(UserDataModel data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(data.toJson()));
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_goalsKey);
    await prefs.remove(_userDataKey);
  }
}
