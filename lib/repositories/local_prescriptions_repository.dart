// BACKEND SWAP: When backend is ready, create
// ApiPrescriptionsRepository implementing PrescriptionsRepository,
// inject it instead of LocalPrescriptionsRepository, and
// no other file needs to change.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/dummy_prescriptions.dart';
import '../models/prescription.dart';
import 'prescriptions_repository.dart';

class LocalPrescriptionsRepository implements PrescriptionsRepository {
  LocalPrescriptionsRepository({this._prefs});

  SharedPreferences? _prefs;

  static const _storageKey = 'prescriptions_v1';

  Future<SharedPreferences> get _store async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<List<Prescription>> _loadPrescriptions() async {
    final prefs = await _store;
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      final seeded = List<Prescription>.from(PrescriptionsData.prescriptions);
      await _savePrescriptions(seeded);
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return List<Prescription>.from(PrescriptionsData.prescriptions);
      }
      final items = decoded
          .whereType<Map>()
          .map((e) => Prescription.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return items.isEmpty
          ? List<Prescription>.from(PrescriptionsData.prescriptions)
          : items;
    } catch (_) {
      return List<Prescription>.from(PrescriptionsData.prescriptions);
    }
  }

  Future<void> _savePrescriptions(List<Prescription> prescriptions) async {
    final prefs = await _store;
    await prefs.setString(
      _storageKey,
      jsonEncode(prescriptions.map((p) => p.toJson()).toList()),
    );
  }

  @override
  Future<List<Prescription>> getPrescriptions() => _loadPrescriptions();

  @override
  Future<Prescription?> getPrescriptionById(String id) async {
    final prescriptions = await _loadPrescriptions();
    try {
      return prescriptions.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
