// BACKEND SWAP: When backend is ready, create
// ApiPrescriptionsRepository implementing PrescriptionsRepository,
// inject it instead of LocalPrescriptionsRepository, and
// no other file needs to change.

import '../models/prescription.dart';

abstract class PrescriptionsRepository {
  Future<List<Prescription>> getPrescriptions();

  Future<Prescription?> getPrescriptionById(String id);
}
