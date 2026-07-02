// BACKEND SWAP: When NestJS backend is ready, create
// ApiRecordsRepository implementing RecordsRepository,
// inject it instead of LocalRecordsRepository, and
// no other file needs to change.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/dummy_records.dart';
import '../models/medical_record.dart';
import '../utils/medical_record_codec.dart';
import 'records_repository.dart';

class LocalRecordsRepository implements RecordsRepository {
  LocalRecordsRepository({this._prefs});

  SharedPreferences? _prefs;

  static const _storageKey = 'medical_records_v1';

  Future<SharedPreferences> get _store async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<List<MedicalRecord>> _loadRecords() async {
    final prefs = await _store;
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      final seeded = List<MedicalRecord>.from(MedicalRecordsData.seedRecords);
      await _saveRecords(seeded);
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return List<MedicalRecord>.from(MedicalRecordsData.seedRecords);
      }

      final records = <MedicalRecord>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final record = MedicalRecordCodec.fromJson(
          Map<String, dynamic>.from(item),
        );
        if (record != null) records.add(record);
      }
      return records.isEmpty
          ? List<MedicalRecord>.from(MedicalRecordsData.seedRecords)
          : records;
    } on FormatException {
      return List<MedicalRecord>.from(MedicalRecordsData.seedRecords);
    }
  }

  Future<void> _saveRecords(List<MedicalRecord> records) async {
    final prefs = await _store;
    final payload = records.map(MedicalRecordCodec.toJson).toList();
    await prefs.setString(_storageKey, jsonEncode(payload));
  }

  @override
  Future<List<MedicalRecord>> getRecords() async {
    return _loadRecords();
  }

  @override
  Future<MedicalRecord> uploadRecord(MedicalRecord record) async {
    final records = await _loadRecords();
    records.insert(0, record);
    await _saveRecords(records);
    return record;
  }

  @override
  Future<bool> downloadRecord(MedicalRecord record) async {
    // File download is handled in the UI via WebFileHelper (web) or
    // path_provider (mobile — TODO when emulator is available).
    return true;
  }
}
