import 'package:flutter/material.dart';

class ScheduleTimeSlot {
  const ScheduleTimeSlot({
    required this.startTime,
    required this.endTime,
    required this.slotDurationMinutes,
  });

  /// 24-hour format, e.g. "09:00".
  final String startTime;
  final String endTime;
  final int slotDurationMinutes;
}

class WeeklyAvailability {
  const WeeklyAvailability({
    required this.weekdaySlots,
    this.bookedSlotKeys = const {},
  });

  /// Weekday keys: 1 = Monday … 7 = Sunday.
  final Map<int, List<ScheduleTimeSlot>> weekdaySlots;

  /// Keys formatted as `yyyy-MM-dd|H:mm` (24-hour).
  final Set<String> bookedSlotKeys;

  static const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const weekdayFull = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  bool hasAvailabilityOnDate(DateTime date) {
    return generateSlotsForDate(date).isNotEmpty;
  }

  bool isDateBookable(DateTime date) {
    if (_isPastDate(date)) return false;
    return hasAvailabilityOnDate(date);
  }

  List<TimeOfDay> generateSlotsForDate(DateTime date) {
    final weekday = date.weekday;
    final blocks = weekdaySlots[weekday];
    if (blocks == null || blocks.isEmpty) return [];

    final slots = <TimeOfDay>[];
    for (final block in blocks) {
      var current = _parseTime(block.startTime);
      final end = _parseTime(block.endTime);
      final endMinutes = end.hour * 60 + end.minute;

      while (true) {
        final currentMinutes = current.hour * 60 + current.minute;
        if (currentMinutes + block.slotDurationMinutes > endMinutes) break;
        slots.add(current);
        current = _addMinutes(current, block.slotDurationMinutes);
      }
    }
    return slots;
  }

  /// Slots for a date, excluding past times when [date] is today.
  List<TimeOfDay> generateBookableSlotsForDate(DateTime date) {
    final slots = generateSlotsForDate(date);
    if (!_isToday(date)) return slots;

    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;
    return slots.where((slot) {
      final slotMinutes = slot.hour * 60 + slot.minute;
      return slotMinutes > nowMinutes;
    }).toList();
  }

  bool isSlotBooked(DateTime date, TimeOfDay time) {
    return bookedSlotKeys.contains(slotKey(date, time));
  }

  bool isSlotSelectable(DateTime date, TimeOfDay time) {
    return !isSlotBooked(date, time) &&
        generateBookableSlotsForDate(date).contains(time);
  }

  /// Full month grid cells (null = padding before/after month).
  static List<DateTime?> buildMonthGrid(DateTime month) {
    final year = month.year;
    final monthIndex = month.month;
    final first = DateTime(year, monthIndex, 1);
    final daysInMonth = DateTime(year, monthIndex + 1, 0).day;
    final leading = first.weekday - 1;

    final cells = <DateTime?>[];
    for (var i = 0; i < leading; i++) {
      cells.add(null);
    }
    for (var day = 1; day <= daysInMonth; day++) {
      cells.add(DateTime(year, monthIndex, day));
    }
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return cells;
  }

  /// Mon–Sun for the week containing [anchor].
  static List<DateTime> buildWeekDays(DateTime anchor) {
    final monday = DateTime(
      anchor.year,
      anchor.month,
      anchor.day,
    ).subtract(Duration(days: anchor.weekday - 1));
    return List.generate(
      7,
      (i) => DateTime(monday.year, monday.month, monday.day + i),
    );
  }

  String summarizeWeeklyHours() {
    if (weekdaySlots.isEmpty) return 'No weekly hours set';

    final lines = <String>[];
    for (var day = 1; day <= 7; day++) {
      final blocks = weekdaySlots[day];
      if (blocks == null || blocks.isEmpty) continue;
      final hours = blocks
          .map(
            (b) =>
                '${formatTime24h(_parseTime(b.startTime))}–${formatTime24h(_parseTime(b.endTime))}',
          )
          .join(', ');
      lines.add('${weekdayShort[day - 1]}: $hours');
    }
    return lines.join('  •  ');
  }

  static String slotKey(DateTime date, TimeOfDay time) {
    final y = date.year;
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d|${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }

  static String formatTime24h(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatTime12h(TimeOfDay time) {
    final hour = time.hour > 12
        ? time.hour - 12
        : (time.hour == 0 ? 12 : time.hour);
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  static String formatDateLabel(DateTime date) {
    final isToday = _isToday(date);
    final dayName = weekdayFull[date.weekday - 1];
    final month = monthNames[date.month - 1];
    if (isToday) return 'Today — $dayName, ${date.day} $month ${date.year}';
    return '$dayName, ${date.day} $month ${date.year}';
  }

  static String monthYearLabel(DateTime month) {
    return '${monthNames[month.month - 1]} ${month.year}';
  }

  static bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  static bool _isPastDate(DateTime date) {
    final today = DateTime.now();
    final normalized = DateTime(date.year, date.month, date.day);
    final todayNorm = DateTime(today.year, today.month, today.day);
    return normalized.isBefore(todayNorm);
  }

  static TimeOfDay _parseTime(String value) {
    final parts = value.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  static TimeOfDay _addMinutes(TimeOfDay time, int minutes) {
    final total = time.hour * 60 + time.minute + minutes;
    return TimeOfDay(hour: total ~/ 60, minute: total % 60);
  }
}

enum ScheduleCalendarMode { month, week }
