import '../models/appointment.dart';

/// When a patient may join a telemedicine call relative to [scheduledDateTime].
enum JoinCallAvailability {
  notTelemedicine,
  tooEarly,
  open,
  missed,
}

class AppointmentJoinUtils {
  AppointmentJoinUtils._();

  static const joinWindowBefore = Duration(minutes: 10);

  static JoinCallAvailability joinAvailability(
    Appointment appointment, {
    DateTime? now,
    bool debugBypass = false,
  }) {
    if (!appointment.isTelemedicine) {
      return JoinCallAvailability.notTelemedicine;
    }
    if (debugBypass) return JoinCallAvailability.open;

    final current = now ?? DateTime.now();
    if (appointment.status == AppointmentStatus.completed ||
        appointment.status == AppointmentStatus.cancelled) {
      return JoinCallAvailability.missed;
    }

    final windowStart =
        appointment.scheduledDateTime.subtract(joinWindowBefore);
    final windowEnd = appointment.slotEndTime;

    if (current.isBefore(windowStart)) {
      return JoinCallAvailability.tooEarly;
    }
    if (current.isAfter(windowEnd)) {
      return JoinCallAvailability.missed;
    }
    return JoinCallAvailability.open;
  }

  static String joinButtonLabel(JoinCallAvailability availability) {
    switch (availability) {
      case JoinCallAvailability.notTelemedicine:
        return 'Join Call';
      case JoinCallAvailability.tooEarly:
        return 'Available 10 min before appointment';
      case JoinCallAvailability.open:
        return 'Join Call';
      case JoinCallAvailability.missed:
        return 'Missed';
    }
  }

  static bool canJoin(
    Appointment appointment, {
    bool debugBypass = false,
  }) {
    return joinAvailability(appointment, debugBypass: debugBypass) ==
        JoinCallAvailability.open;
  }
}
