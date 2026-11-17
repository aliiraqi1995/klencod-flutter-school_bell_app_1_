import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/day_schedule.dart';

class StorageService {
  static const _key = 'schedules_v2';

  Future<Map<int, DaySchedule>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    final map = <int, DaySchedule>{};
    // تهيئة كل الأيام بجدول افتراضي
    for (final d in DaySchedule.weekOrder) {
      map[d] = DaySchedule.defaultsFor(d);
    }
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      for (final e in list) {
        final s = DaySchedule.fromJson(e);
        map[s.weekday] = s;
      }
    }
    return map;
  }

  Future<void> save(Map<int, DaySchedule> schedules) async {
    final prefs = await SharedPreferences.getInstance();
    final list = schedules.values.map((s) => s.toJson()).toList();
    await prefs.setString(_key, jsonEncode(list));
  }
}