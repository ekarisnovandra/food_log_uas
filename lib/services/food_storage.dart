import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_goals.dart';
import '../models/food_product.dart';

class FoodStorage {
  // Kunci tetap sama agar catatan dari FoodLog versi sebelumnya terbaca.
  static const entriesKey = 'foodlog_entries_v1';
  static const indonesiaOnlyKey = 'foodlog_only_indonesia_v1';
  static const goalsKey = 'foodlog_daily_goals_v1';
  final SharedPreferencesAsync _prefs;

  FoodStorage({SharedPreferencesAsync? preferences})
      : _prefs = preferences ?? SharedPreferencesAsync();

  Future<List<FoodEntry>> loadEntries() async {
    final raw = await _prefs.getString(entriesKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    final entries = <FoodEntry>[];
    for (final item in decoded) {
      try {
        if (item is Map) {
          final entry = FoodEntry.fromJson(Map<String, dynamic>.from(item));
          if (entry.grams > 0) entries.add(entry);
        }
      } catch (_) {
        // Jangan hilangkan seluruh catatan jika satu item bermasalah.
      }
    }
    entries.sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    return entries;
  }

  Future<void> saveEntries(List<FoodEntry> entries) => _prefs.setString(
        entriesKey,
        jsonEncode(entries.map((entry) => entry.toJson()).toList()),
      );

  Future<bool> loadIndonesiaOnly() async =>
      await _prefs.getBool(indonesiaOnlyKey) ?? true;

  Future<void> saveIndonesiaOnly(bool value) =>
      _prefs.setBool(indonesiaOnlyKey, value);

  Future<DailyGoals> loadGoals() async {
    final raw = await _prefs.getString(goalsKey);
    if (raw == null || raw.isEmpty) return DailyGoals.defaults();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return DailyGoals.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {
      // Kembali ke nilai default jika data tersimpan tidak valid.
    }
    return DailyGoals.defaults();
  }

  Future<void> saveGoals(DailyGoals goals) =>
      _prefs.setString(goalsKey, jsonEncode(goals.toJson()));
}