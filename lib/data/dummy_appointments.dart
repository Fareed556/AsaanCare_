import '../models/appointment.dart';
import '../data/dummy_doctors.dart';

class AppointmentsData {
  AppointmentsData._();

  static Appointment get upcoming => all.first;

  static final List<Appointment> all = [
    Appointment(
      id: 'apt-1',
      doctorId: '1',
      scheduledDateTime: DateTime.now().add(const Duration(hours: 2)),
      consultationType: AppointmentConsultationType.video,
      status: AppointmentStatus.confirmed,
      hospitalName: 'Doctors Hospital, Lahore',
    ),
    Appointment(
      id: 'apt-2',
      doctorId: '3',
      scheduledDateTime: DateTime.now().add(const Duration(days: 2)),
      consultationType: AppointmentConsultationType.clinic,
      status: AppointmentStatus.pending,
      hospitalName: 'Liaquat National Hospital, Karachi',
    ),
    Appointment(
      id: 'apt-3',
      doctorId: '6',
      scheduledDateTime: DateTime.now().subtract(const Duration(days: 3)),
      consultationType: AppointmentConsultationType.video,
      status: AppointmentStatus.completed,
      hospitalName: 'Children Hospital, Lahore',
    ),
    Appointment(
      id: 'apt-4',
      doctorId: '2',
      scheduledDateTime: DateTime.now().subtract(const Duration(days: 10)),
      consultationType: AppointmentConsultationType.clinic,
      status: AppointmentStatus.completed,
      hospitalName: 'SkinCare Clinic, Karachi',
    ),
    Appointment(
      id: 'apt-5',
      doctorId: '4',
      scheduledDateTime: DateTime.now().subtract(const Duration(days: 20)),
      consultationType: AppointmentConsultationType.audio,
      status: AppointmentStatus.cancelled,
      hospitalName: 'Aga Khan University Hospital, Karachi',
    ),
  ];

  static void add(Appointment appointment) {
    all.insert(0, appointment);
  }

  static void update(Appointment appointment) {
    final index = all.indexWhere((a) => a.id == appointment.id);
    if (index == -1) return;
    all[index] = appointment;
  }

  static List<Appointment> resolved() {
    return all.map((appointment) {
      final doctor = DoctorsData.findById(appointment.doctorId);
      return appointment.copyWith(doctor: doctor);
    }).where((a) => a.doctor != null).toList();
  }

  static List<Appointment> upcomingList() {
    return resolved().where((a) {
      return a.status == AppointmentStatus.confirmed ||
          a.status == AppointmentStatus.pending;
    }).toList();
  }

  static List<Appointment> completedList() {
    return resolved()
        .where((a) => a.status == AppointmentStatus.completed)
        .toList();
  }

  static List<Appointment> cancelledList() {
    return resolved()
        .where((a) => a.status == AppointmentStatus.cancelled)
        .toList();
  }

  static Appointment? findById(String id) {
    try {
      return resolved().firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}
