// BACKEND SWAP: When NestJS backend is ready, create
// ApiScheduleRepository implementing ScheduleRepository,
// inject it instead of LocalScheduleRepository, and
// no other file needs to change.

import '../models/doctor_schedule.dart';

abstract class ScheduleRepository {
  Future<WeeklyAvailability> getSchedule(String doctorId);

  Future<Set<String>> getBookedSlots(String doctorId, DateTime date);
}
