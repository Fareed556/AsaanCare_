// BACKEND SWAP: When NestJS backend is ready, create
// ApiScheduleRepository implementing ScheduleRepository,
// inject it instead of LocalScheduleRepository, and
// no other file needs to change.

import '../models/doctor_schedule.dart';
import 'schedule_repository.dart';

class LocalScheduleRepository implements ScheduleRepository {
  static const _weekdayFull = ScheduleTimeSlot(
    startTime: '09:00',
    endTime: '17:00',
    slotDurationMinutes: 30,
  );
  static const _saturdayHalf = ScheduleTimeSlot(
    startTime: '09:00',
    endTime: '13:00',
    slotDurationMinutes: 30,
  );
  static const _lateStart = ScheduleTimeSlot(
    startTime: '10:00',
    endTime: '18:00',
    slotDurationMinutes: 30,
  );
  static const _earlyEnd = ScheduleTimeSlot(
    startTime: '09:00',
    endTime: '15:00',
    slotDurationMinutes: 30,
  );

  @override
  Future<WeeklyAvailability> getSchedule(String doctorId) async {
    final weekdaySlots = _scheduleForDoctor(doctorId);
    final booked = _generateDemoBookedSlots(doctorId, weekdaySlots);
    return WeeklyAvailability(
      weekdaySlots: weekdaySlots,
      bookedSlotKeys: booked,
    );
  }

  @override
  Future<Set<String>> getBookedSlots(String doctorId, DateTime date) async {
    final schedule = await getSchedule(doctorId);
    final prefix =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}|';
    return schedule.bookedSlotKeys
        .where((key) => key.startsWith(prefix))
        .toSet();
  }

  Map<int, List<ScheduleTimeSlot>> _scheduleForDoctor(String doctorId) {
    switch (doctorId) {
      case '1':
        return {
          1: [_weekdayFull],
          2: [_weekdayFull],
          3: [_weekdayFull],
          4: [_weekdayFull],
          5: [_weekdayFull],
          6: [_saturdayHalf],
        };
      case '2':
        return {
          1: [_lateStart],
          2: [_lateStart],
          3: [_lateStart],
          4: [_lateStart],
          5: [_earlyEnd],
          6: [_saturdayHalf],
        };
      case '3':
        return {
          1: [_weekdayFull],
          2: [_weekdayFull],
          3: [_weekdayFull],
          4: [_weekdayFull],
          5: [_weekdayFull],
        };
      case '4':
        return {
          2: [_lateStart],
          3: [_lateStart],
          4: [_lateStart],
          5: [_lateStart],
          6: [_saturdayHalf],
        };
      case '5':
        return {
          1: [_earlyEnd],
          2: [_earlyEnd],
          3: [_earlyEnd],
          4: [_earlyEnd],
          5: [_earlyEnd],
          6: [_saturdayHalf],
        };
      case '6':
        return {
          1: [_weekdayFull],
          2: [_weekdayFull],
          3: [_weekdayFull],
          4: [_weekdayFull],
          5: [_weekdayFull],
          6: [_saturdayHalf],
        };
      case '7':
        return {
          1: [_lateStart],
          2: [_lateStart],
          3: [_lateStart],
          4: [_lateStart],
          5: [_lateStart],
          6: [_saturdayHalf],
        };
      case '8':
        return {
          2: [_earlyEnd],
          4: [_earlyEnd],
          6: [_saturdayHalf],
        };
      default:
        return {
          1: [_weekdayFull],
          2: [_weekdayFull],
          3: [_weekdayFull],
          4: [_weekdayFull],
          5: [_weekdayFull],
          6: [_saturdayHalf],
        };
    }
  }

  Set<String> _generateDemoBookedSlots(
    String doctorId,
    Map<int, List<ScheduleTimeSlot>> weekdaySlots,
  ) {
    final availability = WeeklyAvailability(weekdaySlots: weekdaySlots);
    final booked = <String>{};
    final now = DateTime.now();

    for (var offset = 0; offset < 14; offset++) {
      final date = DateTime(now.year, now.month, now.day + offset);
      final slots = availability.generateSlotsForDate(date);
      if (slots.isEmpty) continue;

      final seed = (doctorId.hashCode + date.day + date.month) % slots.length;
      booked.add(WeeklyAvailability.slotKey(date, slots[seed % slots.length]));
      if (slots.length > 3) {
        booked.add(
          WeeklyAvailability.slotKey(
            date,
            slots[(seed + 2) % slots.length],
          ),
        );
      }
    }
    return booked;
  }
}
