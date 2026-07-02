import 'package:flutter/material.dart';

enum BmiCategory { underweight, normal, overweight, obese }

enum BloodSugarReadingType { fasting, postMeal, random }

enum ActivityType { walk, yoga, cycling, stretching }

String _readString(Map<String, dynamic> json, String key, String fallback) {
  final value = json[key];
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

int _readInt(Map<String, dynamic> json, String key, int fallback) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

int _clampInt(int value, int min, int max) => value.clamp(min, max).toInt();

double _readDouble(Map<String, dynamic> json, String key, double fallback) {
  final value = json[key];
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? fallback;
  return fallback;
}

bool _readBool(Map<String, dynamic> json, String key, bool fallback) {
  final value = json[key];
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  return fallback;
}

DateTime _readDate(Map<String, dynamic> json, String key, DateTime fallback) {
  final value = json[key];
  if (value is DateTime) return dateOnly(value);
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return dateOnly(parsed);
  }
  return dateOnly(fallback);
}

T _readEnum<T extends Enum>(List<T> values, Object? value, T fallback) {
  final name = value?.toString();
  if (name == null) return fallback;
  for (final item in values) {
    if (item.name == name) return item;
  }
  return fallback;
}

TimeOfDay _readTime(Map<String, dynamic> json) {
  return TimeOfDay(
    hour: _clampInt(_readInt(json, 'hour', 0), 0, 23),
    minute: _clampInt(_readInt(json, 'minute', 0), 0, 59),
  );
}

class MealEntry {
  const MealEntry({
    required this.name,
    required this.calories,
    required this.time,
  });

  final String name;
  final int calories;
  final DateTime time;

  Map<String, dynamic> toJson() => {
        'name': name,
        'calories': calories,
        'time': time.toIso8601String(),
      };

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
        name: _readString(json, 'name', 'Meal'),
        calories: _clampInt(_readInt(json, 'calories', 0), 0, 100000),
        time: DateTime.tryParse(_readString(json, 'time', '')) ??
            DateTime.now(),
      );
}

class BmiEntry {
  const BmiEntry({
    required this.id,
    required this.weightKg,
    required this.heightCm,
    required this.date,
    required this.calculatedBmi,
    required this.category,
  });

  final String id;
  final double weightKg;
  final double heightCm;
  final DateTime date;
  final double calculatedBmi;
  final BmiCategory category;

  static BmiCategory categoryFor(double bmi) {
    if (bmi < 18.5) return BmiCategory.underweight;
    if (bmi < 25) return BmiCategory.normal;
    if (bmi < 30) return BmiCategory.overweight;
    return BmiCategory.obese;
  }

  static double calculate(double weightKg, double heightCm) {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'date': date.toIso8601String(),
        'calculatedBmi': calculatedBmi,
        'category': category.name,
      };

  factory BmiEntry.fromJson(Map<String, dynamic> json) {
    final weight = _readDouble(json, 'weightKg', 0);
    final height = _readDouble(json, 'heightCm', 0);
    final storedBmi = _readDouble(json, 'calculatedBmi', 0);
    final bmi = storedBmi > 0 && storedBmi.isFinite
        ? storedBmi
        : height > 0
            ? calculate(weight, height)
            : 0.0;
    return BmiEntry(
      id: _readString(json, 'id', newId()),
      weightKg: weight,
      heightCm: height,
      date: _readDate(json, 'date', DateTime.now()),
      calculatedBmi: bmi,
      category: _readEnum(
        BmiCategory.values,
        json['category'],
        categoryFor(bmi),
      ),
    );
  }
}

class CalorieEntry {
  const CalorieEntry({
    required this.date,
    required this.targetCalories,
    required this.consumedCalories,
    required this.meals,
  });

  final DateTime date;
  final int targetCalories;
  final int consumedCalories;
  final List<MealEntry> meals;

  Map<String, dynamic> toJson() => {
        'date': _dateKey(date),
        'targetCalories': targetCalories,
        'consumedCalories': consumedCalories,
        'meals': meals.map((m) => m.toJson()).toList(),
      };

  factory CalorieEntry.fromJson(Map<String, dynamic> json) => CalorieEntry(
        date: _readDate(json, 'date', DateTime.now()),
        targetCalories:
            _clampInt(_readInt(json, 'targetCalories', 2000), 1, 100000),
        consumedCalories:
            _clampInt(_readInt(json, 'consumedCalories', 0), 0, 100000),
        meals: (json['meals'] is List ? json['meals'] as List<dynamic> : [])
            .whereType<Map>()
            .map((e) => MealEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class WaterEntry {
  const WaterEntry({
    required this.date,
    required this.glassesConsumed,
    required this.dailyGoalGlasses,
  });

  final DateTime date;
  final int glassesConsumed;
  final int dailyGoalGlasses;

  Map<String, dynamic> toJson() => {
        'date': _dateKey(date),
        'glassesConsumed': glassesConsumed,
        'dailyGoalGlasses': dailyGoalGlasses,
      };

  factory WaterEntry.fromJson(Map<String, dynamic> json) => WaterEntry(
        date: _readDate(json, 'date', DateTime.now()),
        glassesConsumed:
            _clampInt(_readInt(json, 'glassesConsumed', 0), 0, 99),
        dailyGoalGlasses:
            _clampInt(_readInt(json, 'dailyGoalGlasses', 8), 1, 24),
      );
}

class WeightEntry {
  const WeightEntry({
    required this.id,
    required this.date,
    required this.weightKg,
  });

  final String id;
  final DateTime date;
  final double weightKg;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'weightKg': weightKg,
      };

  factory WeightEntry.fromJson(Map<String, dynamic> json) => WeightEntry(
        id: _readString(json, 'id', newId()),
        date: _readDate(json, 'date', DateTime.now()),
        weightKg: _readDouble(json, 'weightKg', 0),
      );
}

class BloodSugarEntry {
  const BloodSugarEntry({
    required this.id,
    required this.date,
    required this.time,
    required this.value,
    required this.readingType,
  });

  final String id;
  final DateTime date;
  final TimeOfDay time;
  final int value;
  final BloodSugarReadingType readingType;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'hour': time.hour,
        'minute': time.minute,
        'value': value,
        'readingType': readingType.name,
      };

  factory BloodSugarEntry.fromJson(Map<String, dynamic> json) =>
      BloodSugarEntry(
        id: _readString(json, 'id', newId()),
        date: _readDate(json, 'date', DateTime.now()),
        time: _readTime(json),
        value: _clampInt(_readInt(json, 'value', 0), 0, 1000),
        readingType: _readEnum(
          BloodSugarReadingType.values,
          json['readingType'],
          BloodSugarReadingType.random,
        ),
      );
}

class BloodPressureEntry {
  const BloodPressureEntry({
    required this.id,
    required this.date,
    required this.time,
    required this.systolic,
    required this.diastolic,
    required this.pulse,
  });

  final String id;
  final DateTime date;
  final TimeOfDay time;
  final int systolic;
  final int diastolic;
  final int pulse;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'hour': time.hour,
        'minute': time.minute,
        'systolic': systolic,
        'diastolic': diastolic,
        'pulse': pulse,
      };

  factory BloodPressureEntry.fromJson(Map<String, dynamic> json) =>
      BloodPressureEntry(
        id: _readString(json, 'id', newId()),
        date: _readDate(json, 'date', DateTime.now()),
        time: _readTime(json),
        systolic: _clampInt(_readInt(json, 'systolic', 0), 0, 400),
        diastolic: _clampInt(_readInt(json, 'diastolic', 0), 0, 300),
        pulse: _clampInt(_readInt(json, 'pulse', 0), 0, 300),
      );
}

class MedicineReminder {
  const MedicineReminder({
    required this.id,
    required this.medicineName,
    required this.dosage,
    required this.times,
    required this.startDate,
    this.endDate,
    required this.isActive,
  });

  final String id;
  final String medicineName;
  final String dosage;
  final List<TimeOfDay> times;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicineName': medicineName,
        'dosage': dosage,
        'times': times
            .map((t) => {'hour': t.hour, 'minute': t.minute})
            .toList(),
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'isActive': isActive,
      };

  factory MedicineReminder.fromJson(Map<String, dynamic> json) {
    final rawTimes = json['times'] is List ? json['times'] as List : const [];
    final times = rawTimes
        .whereType<Map>()
        .map((t) => _readTime(Map<String, dynamic>.from(t)))
        .toList();
    final endDateText = json['endDate']?.toString();
    return MedicineReminder(
      id: _readString(json, 'id', newId()),
      medicineName: _readString(json, 'medicineName', 'Medicine'),
      dosage: _readString(json, 'dosage', ''),
      times: times.isEmpty ? const [TimeOfDay(hour: 8, minute: 0)] : times,
      startDate: _readDate(json, 'startDate', DateTime.now()),
      endDate: endDateText == null || endDateText.isEmpty
          ? null
          : DateTime.tryParse(endDateText),
      isActive: _readBool(json, 'isActive', true),
    );
  }
}

class MedicineTakenLog {
  const MedicineTakenLog({
    required this.reminderId,
    required this.date,
    required this.timeIndex,
  });

  final String reminderId;
  final DateTime date;
  final int timeIndex;

  String get key => '${reminderId}_${_dateKey(date)}_$timeIndex';

  Map<String, dynamic> toJson() => {
        'reminderId': reminderId,
        'date': _dateKey(date),
        'timeIndex': timeIndex,
      };

  factory MedicineTakenLog.fromJson(Map<String, dynamic> json) =>
      MedicineTakenLog(
        reminderId: _readString(json, 'reminderId', ''),
        date: _readDate(json, 'date', DateTime.now()),
        timeIndex: _clampInt(_readInt(json, 'timeIndex', 0), 0, 99),
      );
}

class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.date,
    required this.type,
    required this.durationMinutes,
  });

  final String id;
  final DateTime date;
  final ActivityType type;
  final int durationMinutes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': _dateKey(date),
        'type': type.name,
        'durationMinutes': durationMinutes,
      };

  factory ActivityEntry.fromJson(Map<String, dynamic> json) => ActivityEntry(
        id: _readString(json, 'id', newId()),
        date: _readDate(json, 'date', DateTime.now()),
        type: _readEnum(ActivityType.values, json['type'], ActivityType.walk),
        durationMinutes:
            _clampInt(_readInt(json, 'durationMinutes', 0), 0, 1440),
      );
}

String _dateKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String newId() => DateTime.now().microsecondsSinceEpoch.toString();
