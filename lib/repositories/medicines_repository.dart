// BACKEND SWAP: When backend is ready, create
// ApiMedicinesRepository implementing MedicinesRepository,
// inject it instead of LocalMedicinesRepository, and
// no other file needs to change.

import '../models/medicine.dart';

abstract class MedicinesRepository {
  Future<List<Medicine>> getAllMedicines();

  Future<List<Medicine>> getMedicinesByCategory(MedicineCategory category);

  Future<List<Medicine>> searchMedicines(String query);

  Future<Medicine?> getMedicineById(String id);
}
