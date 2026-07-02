// BACKEND SWAP: When NestJS backend is ready, create
// ApiAppointmentsRepository implementing AppointmentsRepository,
// inject it instead of LocalAppointmentsRepository, and
// no other file needs to change.

import '../data/dummy_appointments.dart';
import '../data/dummy_doctors.dart';
import '../models/appointment.dart';
import 'appointments_repository.dart';

class LocalAppointmentsRepository implements AppointmentsRepository {
  @override
  Future<List<Appointment>> getAppointments() async {
    return AppointmentsData.resolved();
  }

  @override
  Future<Appointment> createAppointment(Appointment appointment) async {
    AppointmentsData.add(appointment);
    return appointment.copyWith(
      doctor: DoctorsData.findById(appointment.doctorId),
    );
  }

  @override
  Future<void> updateAppointment(Appointment appointment) async {
    AppointmentsData.update(appointment);
  }

  @override
  Appointment? findById(String id) {
    return AppointmentsData.findById(id);
  }
}
