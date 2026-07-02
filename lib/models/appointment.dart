import 'doctor.dart';

enum AppointmentStatus { confirmed, pending, cancelled, completed, missed }

enum AppointmentConsultationType { clinic, video, audio, chat }

class Appointment {
  const Appointment({
    required this.id,
    required this.doctorId,
    required this.scheduledDateTime,
    required this.consultationType,
    required this.status,
    required this.hospitalName,
    this.slotDurationMinutes = 30,
    this.doctor,
  });

  final String id;
  final String doctorId;
  final DateTime scheduledDateTime;
  final AppointmentConsultationType consultationType;
  final AppointmentStatus status;
  final String hospitalName;
  final int slotDurationMinutes;
  final Doctor? doctor;

  /// Alias kept for older references.
  DateTime get dateTime => scheduledDateTime;

  bool get isTelemedicine =>
      consultationType == AppointmentConsultationType.video ||
      consultationType == AppointmentConsultationType.audio;

  DateTime get slotEndTime =>
      scheduledDateTime.add(Duration(minutes: slotDurationMinutes));

  Appointment copyWith({
    String? id,
    String? doctorId,
    DateTime? scheduledDateTime,
    AppointmentConsultationType? consultationType,
    AppointmentStatus? status,
    String? hospitalName,
    int? slotDurationMinutes,
    Doctor? doctor,
  }) {
    return Appointment(
      id: id ?? this.id,
      doctorId: doctorId ?? this.doctorId,
      scheduledDateTime: scheduledDateTime ?? this.scheduledDateTime,
      consultationType: consultationType ?? this.consultationType,
      status: status ?? this.status,
      hospitalName: hospitalName ?? this.hospitalName,
      slotDurationMinutes: slotDurationMinutes ?? this.slotDurationMinutes,
      doctor: doctor ?? this.doctor,
    );
  }
}

class ConsultationSessionArgs {
  const ConsultationSessionArgs({
    required this.appointment,
    required this.isVideo,
  });

  final Appointment appointment;
  final bool isVideo;
}
