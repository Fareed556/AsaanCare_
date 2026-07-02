// BACKEND SWAP: When backend is ready, create
// ApiMedicinesRepository implementing MedicinesRepository,
// inject it instead of LocalMedicinesRepository, and
// no other file needs to change.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/dummy_medicines.dart';
import '../models/medicine.dart';
import 'medicines_repository.dart';

class LocalMedicinesRepository implements MedicinesRepository {
  LocalMedicinesRepository({this._prefs});

  SharedPreferences? _prefs;

  static const _storageKey = 'pharmacy_medicines_v1';

  Future<SharedPreferences> get _store async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<List<Medicine>> _loadMedicines() async {
    final prefs = await _store;
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      final seeded = List<Medicine>.from(MedicinesData.medicines);
      await _saveMedicines(seeded);
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return List<Medicine>.from(MedicinesData.medicines);
      }
      final medicines = decoded
          .whereType<Map>()
          .map((e) => Medicine.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return medicines.isEmpty
          ? List<Medicine>.from(MedicinesData.medicines)
          : medicines;
    } catch (_) {
      return List<Medicine>.from(MedicinesData.medicines);
    }
  }

  Future<void> _saveMedicines(List<Medicine> medicines) async {
    final prefs = await _store;
    await prefs.setString(
      _storageKey,
      jsonEncode(medicines.map((m) => m.toJson()).toList()),
    );
  }

  @override
  Future<List<Medicine>> getAllMedicines() => _loadMedicines();

  @override
  Future<List<Medicine>> getMedicinesByCategory(MedicineCategory category) async {
    final medicines = await _loadMedicines();
    return medicines.where((m) => m.category == category).toList();
  }

  @override
  Future<List<Medicine>> searchMedicines(String query) async {
    final medicines = await _loadMedicines();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return medicines;
    return medicines
        .where(
          (m) =>
              m.name.toLowerCase().contains(q) ||
              m.genericName.toLowerCase().contains(q) ||
              m.brand.toLowerCase().contains(q),
        )
        .toList();
  }

  @override
  Future<Medicine?> getMedicineById(String id) async {
    final medicines = await _loadMedicines();
    try {
      return medicines.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }
}
