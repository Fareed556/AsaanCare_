// BACKEND SWAP: When NestJS backend is ready, create
// ApiHealthRepository implementing HealthRepository,
// inject it instead of LocalHealthRepository, and
// no other file needs to change.

import 'package:flutter/material.dart';

import '../models/health_data.dart';

abstract class HealthRepository {
  // BMI
  Future<List<BmiEntry>> getBmiHistory();
  Future<BmiEntry> addBmiEntry({
    required double weightKg,
    required double heightCm,
  });
  Future<void> deleteBmiEntry(String id);

  // Calories
  Future<int> getCalorieTarget();
  Future<void> setCalorieTarget(int target);
  Future<CalorieEntry> getCaloriesForDate(DateTime date);
  Future<MealEntry> addMeal({
    required DateTime date,
    required String name,
    required int calories,
  });

  // Water
  Future<WaterEntry> getWaterForDate(DateTime date);
  Future<WaterEntry> addWaterGlass(DateTime date);
  Future<void> setWaterGoal(int glasses);

  // Weight
  Future<List<WeightEntry>> getWeightHistory();
  Future<WeightEntry> addWeightEntry(double weightKg, DateTime date);
  Future<void> deleteWeightEntry(String id);

  // Blood sugar
  Future<List<BloodSugarEntry>> getBloodSugarHistory();
  Future<BloodSugarEntry> addBloodSugarEntry({
    required int value,
    required BloodSugarReadingType readingType,
    required DateTime date,
    required TimeOfDay time,
  });
  Future<void> deleteBloodSugarEntry(String id);

  // Blood pressure
  Future<List<BloodPressureEntry>> getBloodPressureHistory();
  Future<BloodPressureEntry> addBloodPressureEntry({
    required int systolic,
    required int diastolic,
    required int pulse,
    required DateTime date,
    required TimeOfDay time,
  });
  Future<void> deleteBloodPressureEntry(String id);

  // Medicine
  Future<List<MedicineReminder>> getMedicineReminders();
  Future<MedicineReminder> addMedicineReminder(MedicineReminder reminder);
  Future<MedicineReminder> updateMedicineReminder(MedicineReminder reminder);
  Future<void> deleteMedicineReminder(String id);
  Future<bool> isMedicineTaken({
    required String reminderId,
    required DateTime date,
    required int timeIndex,
  });
  Future<void> toggleMedicineTaken({
    required String reminderId,
    required DateTime date,
    required int timeIndex,
  });
  Future<List<MedicineTakenLog>> getMedicineTakenLogsForDate(DateTime date);

  // Activities
  Future<List<ActivityEntry>> getActivitiesForDate(DateTime date);
  Future<ActivityEntry> setActivityDuration({
    required ActivityType type,
    required DateTime date,
    required int durationMinutes,
  });

  // Health score helper inputs
  Future<int> calculateHealthScore(DateTime date);
}
