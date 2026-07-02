// BACKEND SWAP: When NestJS backend is ready, create
// ApiHealthRepository implementing HealthRepository,
// inject it instead of LocalHealthRepository, and
// no other file needs to change.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/health_data.dart';
import 'health_repository.dart';

class LocalHealthRepository implements HealthRepository {
  LocalHealthRepository({this._prefs});

  SharedPreferences? _prefs;

  static const _kBmi = 'health_bmi_entries';
  static const _kCalorieTarget = 'health_calorie_target';
  static const _kCalorieDays = 'health_calorie_days';
  static const _kWaterDays = 'health_water_days';
  static const _kWaterGoal = 'health_water_goal';
  static const _kWeight = 'health_weight_entries';
  static const _kBloodSugar = 'health_blood_sugar_entries';
  static const _kBloodPressure = 'health_blood_pressure_entries';
  static const _kMedicineReminders = 'health_medicine_reminders';
  static const _kMedicineTaken = 'health_medicine_taken';
  static const _kActivities = 'health_activity_entries';
  static const _kMaxWaterGoal = 24;

  Future<SharedPreferences> get _store async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<List<Map<String, dynamic>>> _readList(String key) async {
    final prefs = await _store;
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeList(String key, List<Map<String, dynamic>> items) async {
    final prefs = await _store;
    await prefs.setString(key, jsonEncode(items));
  }

  Future<Map<String, dynamic>> _readMap(String key) async {
    final prefs = await _store;
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeMap(String key, Map<String, dynamic> map) async {
    final prefs = await _store;
    await prefs.setString(key, jsonEncode(map));
  }

  @override
  Future<List<BmiEntry>> getBmiHistory() async {
    final items = await _readList(_kBmi);
    final entries = <BmiEntry>[];
    for (final item in items) {
      try {
        entries.add(BmiEntry.fromJson(item));
      } catch (_) {}
    }
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  Future<BmiEntry> addBmiEntry({
    required double weightKg,
    required double heightCm,
  }) async {
    final bmi = BmiEntry.calculate(weightKg, heightCm);
    final entry = BmiEntry(
      id: newId(),
      weightKg: weightKg,
      heightCm: heightCm,
      date: DateTime.now(),
      calculatedBmi: bmi,
      category: BmiEntry.categoryFor(bmi),
    );
    final items = await _readList(_kBmi);
    items.insert(0, entry.toJson());
    await _writeList(_kBmi, items);
    return entry;
  }

  @override
  Future<void> deleteBmiEntry(String id) async {
    final items = await _readList(_kBmi);
    items.removeWhere((e) => e['id'] == id);
    await _writeList(_kBmi, items);
  }

  @override
  Future<int> getCalorieTarget() async {
    final prefs = await _store;
    return prefs.getInt(_kCalorieTarget) ?? 2000;
  }

  @override
  Future<void> setCalorieTarget(int target) async {
    final prefs = await _store;
    await prefs.setInt(_kCalorieTarget, target);
  }

  @override
  Future<CalorieEntry> getCaloriesForDate(DateTime date) async {
    final key = _dateKey(date);
    final map = await _readMap(_kCalorieDays);
    final target = await getCalorieTarget();
    if (!map.containsKey(key)) {
      return CalorieEntry(
        date: dateOnly(date),
        targetCalories: target,
        consumedCalories: 0,
        meals: const [],
      );
    }
    try {
      final stored = map[key];
      if (stored is! Map) throw const FormatException('Invalid calorie day');
      return CalorieEntry.fromJson(Map<String, dynamic>.from(stored));
    } catch (_) {
      return CalorieEntry(
        date: dateOnly(date),
        targetCalories: target,
        consumedCalories: 0,
        meals: const [],
      );
    }
  }

  @override
  Future<MealEntry> addMeal({
    required DateTime date,
    required String name,
    required int calories,
  }) async {
    final key = _dateKey(date);
    final map = await _readMap(_kCalorieDays);
    final current = await getCaloriesForDate(date);
    final meal = MealEntry(
      name: name,
      calories: calories,
      time: DateTime.now(),
    );
    final updated = CalorieEntry(
      date: dateOnly(date),
      targetCalories: current.targetCalories,
      consumedCalories: current.consumedCalories + calories,
      meals: [...current.meals, meal],
    );
    map[key] = updated.toJson();
    await _writeMap(_kCalorieDays, map);
    return meal;
  }

  @override
  Future<WaterEntry> getWaterForDate(DateTime date) async {
    final key = _dateKey(date);
    final map = await _readMap(_kWaterDays);
    final goal = await _waterGoal();
    if (!map.containsKey(key)) {
      return WaterEntry(
        date: dateOnly(date),
        glassesConsumed: 0,
        dailyGoalGlasses: goal,
      );
    }
    try {
      final stored = map[key];
      if (stored is! Map) throw const FormatException('Invalid water day');
      return WaterEntry.fromJson(Map<String, dynamic>.from(stored));
    } catch (_) {
      return WaterEntry(
        date: dateOnly(date),
        glassesConsumed: 0,
        dailyGoalGlasses: goal,
      );
    }
  }

  Future<int> _waterGoal() async {
    final prefs = await _store;
    return (prefs.getInt(_kWaterGoal) ?? 8).clamp(1, _kMaxWaterGoal).toInt();
  }

  @override
  Future<WaterEntry> addWaterGlass(DateTime date) async {
    final key = _dateKey(date);
    final map = await _readMap(_kWaterDays);
    final current = await getWaterForDate(date);
    final updated = WaterEntry(
      date: dateOnly(date),
      glassesConsumed: current.glassesConsumed + 1,
      dailyGoalGlasses: current.dailyGoalGlasses,
    );
    map[key] = updated.toJson();
    await _writeMap(_kWaterDays, map);
    return updated;
  }

  @override
  Future<void> setWaterGoal(int glasses) async {
    final safeGoal = glasses.clamp(1, _kMaxWaterGoal).toInt();
    final prefs = await _store;
    await prefs.setInt(_kWaterGoal, safeGoal);
    final today = await getWaterForDate(DateTime.now());
    final key = _dateKey(DateTime.now());
    final map = await _readMap(_kWaterDays);
    map[key] = WaterEntry(
      date: today.date,
      glassesConsumed: today.glassesConsumed,
      dailyGoalGlasses: safeGoal,
    ).toJson();
    await _writeMap(_kWaterDays, map);
  }

  List<T> _parseList<T>(
    List<Map<String, dynamic>> items,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final result = <T>[];
    for (final item in items) {
      try {
        result.add(fromJson(item));
      } catch (_) {}
    }
    return result;
  }

  @override
  Future<List<WeightEntry>> getWeightHistory() async {
    final items = await _readList(_kWeight);
    final entries = _parseList(items, WeightEntry.fromJson);
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  Future<WeightEntry> addWeightEntry(double weightKg, DateTime date) async {
    final entry = WeightEntry(
      id: newId(),
      date: dateOnly(date),
      weightKg: weightKg,
    );
    final items = await _readList(_kWeight);
    items.insert(0, entry.toJson());
    await _writeList(_kWeight, items);
    return entry;
  }

  @override
  Future<void> deleteWeightEntry(String id) async {
    final items = await _readList(_kWeight);
    items.removeWhere((e) => e['id'] == id);
    await _writeList(_kWeight, items);
  }

  @override
  Future<List<BloodSugarEntry>> getBloodSugarHistory() async {
    final items = await _readList(_kBloodSugar);
    final entries = _parseList(items, BloodSugarEntry.fromJson);
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  Future<BloodSugarEntry> addBloodSugarEntry({
    required int value,
    required BloodSugarReadingType readingType,
    required DateTime date,
    required TimeOfDay time,
  }) async {
    final entry = BloodSugarEntry(
      id: newId(),
      date: dateOnly(date),
      time: time,
      value: value,
      readingType: readingType,
    );
    final items = await _readList(_kBloodSugar);
    items.insert(0, entry.toJson());
    await _writeList(_kBloodSugar, items);
    return entry;
  }

  @override
  Future<void> deleteBloodSugarEntry(String id) async {
    final items = await _readList(_kBloodSugar);
    items.removeWhere((e) => e['id'] == id);
    await _writeList(_kBloodSugar, items);
  }

  @override
  Future<List<BloodPressureEntry>> getBloodPressureHistory() async {
    final items = await _readList(_kBloodPressure);
    final entries = _parseList(items, BloodPressureEntry.fromJson);
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  Future<BloodPressureEntry> addBloodPressureEntry({
    required int systolic,
    required int diastolic,
    required int pulse,
    required DateTime date,
    required TimeOfDay time,
  }) async {
    final entry = BloodPressureEntry(
      id: newId(),
      date: dateOnly(date),
      time: time,
      systolic: systolic,
      diastolic: diastolic,
      pulse: pulse,
    );
    final items = await _readList(_kBloodPressure);
    items.insert(0, entry.toJson());
    await _writeList(_kBloodPressure, items);
    return entry;
  }

  @override
  Future<void> deleteBloodPressureEntry(String id) async {
    final items = await _readList(_kBloodPressure);
    items.removeWhere((e) => e['id'] == id);
    await _writeList(_kBloodPressure, items);
  }

  @override
  Future<List<MedicineReminder>> getMedicineReminders() async {
    final items = await _readList(_kMedicineReminders);
    return _parseList(items, MedicineReminder.fromJson);
  }

  @override
  Future<MedicineReminder> addMedicineReminder(
    MedicineReminder reminder,
  ) async {
    final items = await _readList(_kMedicineReminders);
    items.add(reminder.toJson());
    await _writeList(_kMedicineReminders, items);
    return reminder;
  }

  @override
  Future<MedicineReminder> updateMedicineReminder(
    MedicineReminder reminder,
  ) async {
    final items = await _readList(_kMedicineReminders);
    final index = items.indexWhere((e) => e['id'] == reminder.id);
    if (index != -1) items[index] = reminder.toJson();
    await _writeList(_kMedicineReminders, items);
    return reminder;
  }

  @override
  Future<void> deleteMedicineReminder(String id) async {
    final items = await _readList(_kMedicineReminders);
    items.removeWhere((e) => e['id'] == id);
    await _writeList(_kMedicineReminders, items);
    final taken = await _readList(_kMedicineTaken);
    taken.removeWhere((e) => e['reminderId'] == id);
    await _writeList(_kMedicineTaken, taken);
  }

  @override
  Future<bool> isMedicineTaken({
    required String reminderId,
    required DateTime date,
    required int timeIndex,
  }) async {
    final logs = await getMedicineTakenLogsForDate(date);
    return logs.any(
      (l) => l.reminderId == reminderId && l.timeIndex == timeIndex,
    );
  }

  @override
  Future<void> toggleMedicineTaken({
    required String reminderId,
    required DateTime date,
    required int timeIndex,
  }) async {
    final items = await _readList(_kMedicineTaken);
    final key = '${reminderId}_${_dateKey(date)}_$timeIndex';
    final existing = items.indexWhere((e) {
      try {
        final log = MedicineTakenLog.fromJson(e);
        return log.key == key;
      } catch (_) {
        return false;
      }
    });
    if (existing != -1) {
      items.removeAt(existing);
    } else {
      items.add(
        MedicineTakenLog(
          reminderId: reminderId,
          date: dateOnly(date),
          timeIndex: timeIndex,
        ).toJson(),
      );
    }
    await _writeList(_kMedicineTaken, items);
  }

  @override
  Future<List<MedicineTakenLog>> getMedicineTakenLogsForDate(
    DateTime date,
  ) async {
    final items = await _readList(_kMedicineTaken);
    final dayKey = _dateKey(date);
    return _parseList(items, MedicineTakenLog.fromJson)
        .where((l) => _dateKey(l.date) == dayKey)
        .toList();
  }

  @override
  Future<List<ActivityEntry>> getActivitiesForDate(DateTime date) async {
    final key = _dateKey(date);
    final items = await _readList(_kActivities);
    return _parseList(items, ActivityEntry.fromJson)
        .where((a) => _dateKey(a.date) == key)
        .toList();
  }

  @override
  Future<ActivityEntry> setActivityDuration({
    required ActivityType type,
    required DateTime date,
    required int durationMinutes,
  }) async {
    final items = await _readList(_kActivities);
    final key = _dateKey(date);
    final existingIndex = items.indexWhere((e) {
      try {
        final entry = ActivityEntry.fromJson(e);
        return _dateKey(entry.date) == key && entry.type == type;
      } catch (_) {
        return false;
      }
    });
    final entry = ActivityEntry(
      id: existingIndex != -1
          ? (items[existingIndex]['id']?.toString().trim().isNotEmpty ?? false)
              ? items[existingIndex]['id'].toString()
              : newId()
          : newId(),
      date: dateOnly(date),
      type: type,
      durationMinutes: durationMinutes,
    );
    if (existingIndex != -1) {
      items[existingIndex] = entry.toJson();
    } else {
      items.add(entry.toJson());
    }
    await _writeList(_kActivities, items);
    return entry;
  }

  /// Heuristic wellness score (not medical advice):
  /// - Water intake vs goal: up to 25 pts
  /// - Calorie intake within 90–110% of target: up to 25 pts
  /// - Latest BMI category: up to 25 pts (normal=25, under/over=15, obese=10)
  /// - Activity minutes vs 60 min goal: up to 25 pts
  @override
  Future<int> calculateHealthScore(DateTime date) async {
    final water = await getWaterForDate(date);
    final calories = await getCaloriesForDate(date);
    final bmiHistory = await getBmiHistory();
    final activities = await getActivitiesForDate(date);

    final waterScore = water.dailyGoalGlasses == 0
        ? 0
        : ((water.glassesConsumed / water.dailyGoalGlasses).clamp(0.0, 1.0) * 25)
            .round();

    double calorieRatio = calories.targetCalories == 0
        ? 0
        : calories.consumedCalories / calories.targetCalories;
    int calorieScore;
    if (calorieRatio >= 0.9 && calorieRatio <= 1.1) {
      calorieScore = 25;
    } else {
      calorieScore =
          (25 - ((calorieRatio - 1.0).abs().clamp(0.0, 1.0) * 25)).round();
    }

    int bmiScore = 10;
    if (bmiHistory.isNotEmpty) {
      switch (bmiHistory.first.category) {
        case BmiCategory.normal:
          bmiScore = 25;
        case BmiCategory.underweight:
        case BmiCategory.overweight:
          bmiScore = 15;
        case BmiCategory.obese:
          bmiScore = 10;
      }
    } else {
      bmiScore = 15;
    }

    final activityMinutes =
        activities.fold<int>(0, (sum, a) => sum + a.durationMinutes);
    final activityScore =
        ((activityMinutes / 60).clamp(0.0, 1.0) * 25).round();

    return (waterScore + calorieScore + bmiScore + activityScore).clamp(0, 100).toInt();
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
