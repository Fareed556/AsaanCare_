// BACKEND SWAP: When NestJS backend is ready, create
// ApiAppointmentsRepository implementing AppointmentsRepository,
// inject it instead of LocalAppointmentsRepository, and
// no other file needs to change.

import '../models/appointment.dart';

abstract class AppointmentsRepository {
  Future<List<Appointment>> getAppointments();

  Future<Appointment> createAppointment(Appointment appointment);

  Future<void> updateAppointment(Appointment appointment);

  Appointment? findById(String id);
}
