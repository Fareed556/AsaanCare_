import 'health_data.dart';

enum PrescriptionFoodTiming { beforeFood, afterFood }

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

class PrescriptionMedicine {
  const PrescriptionMedicine({
    required this.id,
    required this.name,
    required this.genericName,
    required this.dosage,
    required this.frequency,
    required this.durationDays,
    required this.foodTiming,
    required this.morningCount,
    required this.afternoonCount,
    required this.nightCount,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String genericName;
  final String dosage;
  final String frequency;
  final int durationDays;
  final PrescriptionFoodTiming foodTiming;
  final int morningCount;
  final int afternoonCount;
  final int nightCount;
  final String imageUrl;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'genericName': genericName,
        'dosage': dosage,
        'frequency': frequency,
        'durationDays': durationDays,
        'foodTiming': foodTiming.name,
        'morningCount': morningCount,
        'afternoonCount': afternoonCount,
        'nightCount': nightCount,
        'imageUrl': imageUrl,
      };

  factory PrescriptionMedicine.fromJson(Map<String, dynamic> json) =>
      PrescriptionMedicine(
        id: _readString(json, 'id', newId()),
        name: _readString(json, 'name', 'Medicine'),
        genericName: _readString(json, 'genericName', ''),
        dosage: _readString(json, 'dosage', ''),
        frequency: _readString(json, 'frequency', ''),
        durationDays: _readInt(json, 'durationDays', 1),
        foodTiming: _readEnum(
          PrescriptionFoodTiming.values,
          json['foodTiming'],
          PrescriptionFoodTiming.afterFood,
        ),
        morningCount: _readInt(json, 'morningCount', 0),
        afternoonCount: _readInt(json, 'afternoonCount', 0),
        nightCount: _readInt(json, 'nightCount', 0),
        imageUrl: _readString(json, 'imageUrl', ''),
      );
}

class PrescriptionTest {
  const PrescriptionTest({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };

  factory PrescriptionTest.fromJson(Map<String, dynamic> json) =>
      PrescriptionTest(
        id: _readString(json, 'id', newId()),
        name: _readString(json, 'name', 'Test'),
      );
}

class Prescription {
  const Prescription({
    required this.id,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.doctorName,
    required this.doctorQualification,
    required this.doctorSpecialty,
    required this.doctorPmdcNumber,
    required this.doctorIsVerified,
    required this.prescriptionDate,
    required this.diagnosis,
    required this.symptoms,
    required this.notes,
    required this.medicines,
    required this.tests,
    required this.advice,
    required this.followUpDate,
    required this.followUpDoctorName,
  });

  final String id;
  final String patientName;
  final int patientAge;
  final String patientGender;
  final String doctorName;
  final String doctorQualification;
  final String doctorSpecialty;
  final String doctorPmdcNumber;
  final bool doctorIsVerified;
  final DateTime prescriptionDate;
  final String diagnosis;
  final String symptoms;
  final String notes;
  final List<PrescriptionMedicine> medicines;
  final List<PrescriptionTest> tests;
  final List<String> advice;
  final DateTime followUpDate;
  final String followUpDoctorName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientName': patientName,
        'patientAge': patientAge,
        'patientGender': patientGender,
        'doctorName': doctorName,
        'doctorQualification': doctorQualification,
        'doctorSpecialty': doctorSpecialty,
        'doctorPmdcNumber': doctorPmdcNumber,
        'doctorIsVerified': doctorIsVerified,
        'prescriptionDate': prescriptionDate.toIso8601String(),
        'diagnosis': diagnosis,
        'symptoms': symptoms,
        'notes': notes,
        'medicines': medicines.map((m) => m.toJson()).toList(),
        'tests': tests.map((t) => t.toJson()).toList(),
        'advice': advice,
        'followUpDate': followUpDate.toIso8601String(),
        'followUpDoctorName': followUpDoctorName,
      };

  factory Prescription.fromJson(Map<String, dynamic> json) => Prescription(
        id: _readString(json, 'id', newId()),
        patientName: _readString(json, 'patientName', 'Patient'),
        patientAge: _readInt(json, 'patientAge', 0),
        patientGender: _readString(json, 'patientGender', ''),
        doctorName: _readString(json, 'doctorName', 'Doctor'),
        doctorQualification: _readString(json, 'doctorQualification', ''),
        doctorSpecialty: _readString(json, 'doctorSpecialty', ''),
        doctorPmdcNumber: _readString(json, 'doctorPmdcNumber', ''),
        doctorIsVerified: _readBool(json, 'doctorIsVerified', false),
        prescriptionDate: _readDate(json, 'prescriptionDate', DateTime.now()),
        diagnosis: _readString(json, 'diagnosis', ''),
        symptoms: _readString(json, 'symptoms', ''),
        notes: _readString(json, 'notes', ''),
        medicines: (json['medicines'] is List ? json['medicines'] as List : [])
            .whereType<Map>()
            .map((e) =>
                PrescriptionMedicine.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        tests: (json['tests'] is List ? json['tests'] as List : [])
            .whereType<Map>()
            .map((e) => PrescriptionTest.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        advice: (json['advice'] is List ? json['advice'] as List : [])
            .map((e) => e.toString())
            .toList(),
        followUpDate: _readDate(json, 'followUpDate', DateTime.now()),
        followUpDoctorName: _readString(json, 'followUpDoctorName', ''),
      );
}
