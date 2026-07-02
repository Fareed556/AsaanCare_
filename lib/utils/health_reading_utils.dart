import '../models/health_data.dart';
import '../theme/app_colors.dart';
import 'package:flutter/material.dart';

class HealthReadingUtils {
  HealthReadingUtils._();

  static Color bmiColor(BmiCategory category) {
    switch (category) {
      case BmiCategory.underweight:
        return AppColors.infoBlue;
      case BmiCategory.normal:
        return AppColors.green;
      case BmiCategory.overweight:
        return AppColors.warning;
      case BmiCategory.obese:
        return AppColors.danger;
    }
  }

  static String bmiLabel(BmiCategory category) {
    switch (category) {
      case BmiCategory.underweight:
        return 'Underweight';
      case BmiCategory.normal:
        return 'Normal';
      case BmiCategory.overweight:
        return 'Overweight';
      case BmiCategory.obese:
        return 'Obese';
    }
  }

  /// Fasting: 70–100 normal; Post-meal: <140 normal; Random: <140 normal.
  static Color bloodSugarColor(int value, BloodSugarReadingType type) {
    switch (type) {
      case BloodSugarReadingType.fasting:
        if (value < 70) return AppColors.infoBlue;
        if (value <= 100) return AppColors.green;
        if (value <= 125) return AppColors.warning;
        return AppColors.danger;
      case BloodSugarReadingType.postMeal:
        if (value < 140) return AppColors.green;
        if (value <= 180) return AppColors.warning;
        return AppColors.danger;
      case BloodSugarReadingType.random:
        if (value < 140) return AppColors.green;
        if (value <= 200) return AppColors.warning;
        return AppColors.danger;
    }
  }

  static String bloodSugarLabel(int value, BloodSugarReadingType type) {
    final color = bloodSugarColor(value, type);
    if (color == AppColors.green) return 'Normal';
    if (color == AppColors.infoBlue) return 'Low';
    if (color == AppColors.warning) return 'Elevated';
    return 'High';
  }

  /// Standard adult BP categories (mmHg).
  static Color bloodPressureColor(int systolic, int diastolic) {
    if (systolic < 120 && diastolic < 80) return AppColors.green;
    if (systolic < 130 && diastolic < 80) return AppColors.warning;
    if (systolic < 140 || diastolic < 90) return AppColors.warning;
    return AppColors.danger;
  }

  static String bloodPressureLabel(int systolic, int diastolic) {
    final color = bloodPressureColor(systolic, diastolic);
    if (color == AppColors.green) return 'Normal';
    if (color == AppColors.warning && systolic < 140) return 'Elevated';
    if (color == AppColors.warning) return 'High (Stage 1)';
    return 'High (Stage 2)';
  }

  static String scoreMotivation(int score) {
    if (score >= 80) return 'Great! Keep it up';
    if (score >= 50) return 'Good progress';
    return "Let's improve today";
  }

  static String formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }
}

const String kMedicalDisclaimer =
    'For tracking purposes only — consult your doctor for medical advice.';
