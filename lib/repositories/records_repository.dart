// BACKEND SWAP: When NestJS backend is ready, create
// ApiRecordsRepository implementing RecordsRepository,
// inject it instead of LocalRecordsRepository, and
// no other file needs to change.

import '../models/medical_record.dart';

abstract class RecordsRepository {
  Future<List<MedicalRecord>> getRecords();

  Future<MedicalRecord> uploadRecord(MedicalRecord record);

  Future<bool> downloadRecord(MedicalRecord record);
}
