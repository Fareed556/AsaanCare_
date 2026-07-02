import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/doctor_schedule.dart';
import '../../theme/app_colors.dart';

class ScheduleCalendar extends StatelessWidget {
  const ScheduleCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.availability,
    required this.mode,
    required this.onModeChanged,
    required this.onMonthShift,
    required this.onDateSelected,
    this.loading = false,
  });

  final DateTime focusedMonth;
  final DateTime? selectedDate;
  final WeeklyAvailability? availability;
  final ScheduleCalendarMode mode;
  final ValueChanged<ScheduleCalendarMode> onModeChanged;
  final ValueChanged<int> onMonthShift;
  final ValueChanged<DateTime> onDateSelected;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ModeToggle(mode: mode, onChanged: onModeChanged),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              onPressed: loading ? null : () => onMonthShift(-1),
              icon: const Icon(Icons.chevron_left_rounded),
              color: AppColors.dark,
            ),
            Expanded(
              child: Text(
                _headerLabel,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.dark,
                ),
              ),
            ),
            IconButton(
              onPressed: loading ? null : () => onMonthShift(1),
              icon: const Icon(Icons.chevron_right_rounded),
              color: AppColors.dark,
            ),
          ],
        ),
        const SizedBox(height: 8),
        _WeekdayHeaderRow(),
        const SizedBox(height: 6),
        if (loading)
          const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (mode == ScheduleCalendarMode.month)
          _MonthGrid(
            focusedMonth: focusedMonth,
            selectedDate: selectedDate,
            availability: availability,
            onDateSelected: onDateSelected,
          )
        else
          _WeekRow(
            anchor: selectedDate ?? DateTime.now(),
            selectedDate: selectedDate,
            availability: availability,
            onDateSelected: onDateSelected,
          ),
      ],
    );
  }

  String get _headerLabel {
    if (mode == ScheduleCalendarMode.week) {
      final anchor = selectedDate ?? DateTime.now();
      final week = WeeklyAvailability.buildWeekDays(anchor);
      final start = week.first;
      final end = week.last;
      if (start.month == end.month) {
        return '${start.day}–${end.day} ${WeeklyAvailability.monthNames[start.month - 1]} ${start.year}';
      }
      return '${start.day} ${WeeklyAvailability.monthNames[start.month - 1]} – ${end.day} ${WeeklyAvailability.monthNames[end.month - 1]} ${end.year}';
    }
    return WeeklyAvailability.monthYearLabel(focusedMonth);
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.onChanged});

  final ScheduleCalendarMode mode;
  final ValueChanged<ScheduleCalendarMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.lightBlue),
      ),
      child: Row(
        children: [
          _tab('Month', ScheduleCalendarMode.month),
          _tab('Week', ScheduleCalendarMode.week),
        ],
      ),
    );
  }

  Expanded _tab(String label, ScheduleCalendarMode value) {
    final selected = mode == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.white : AppColors.grey,
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekdayHeaderRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: WeeklyAvailability.weekdayShort
          .map(
            (day) => Expanded(
              child: Text(
                day,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.grey,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.focusedMonth,
    required this.selectedDate,
    required this.availability,
    required this.onDateSelected,
  });

  final DateTime focusedMonth;
  final DateTime? selectedDate;
  final WeeklyAvailability? availability;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final cells = WeeklyAvailability.buildMonthGrid(focusedMonth);

    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: cells.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 1.05,
        ),
        itemBuilder: (context, index) {
          final date = cells[index];
          if (date == null) return const SizedBox.shrink();
          return _DayCell(
            date: date,
            selected: _isSameDay(date, selectedDate),
            disabled: !_isBookable(date),
            noAvailability: availability != null &&
                !availability!.hasAvailabilityOnDate(date) &&
                !_isPast(date),
            onTap: () => onDateSelected(date),
          );
        },
      ),
    );
  }

  bool _isBookable(DateTime date) {
    return availability?.isDateBookable(date) ?? false;
  }

  bool _isPast(DateTime date) {
    final today = DateTime.now();
    final norm = DateTime(date.year, date.month, date.day);
    final todayNorm = DateTime(today.year, today.month, today.day);
    return norm.isBefore(todayNorm);
  }

  bool _isSameDay(DateTime a, DateTime? b) {
    if (b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.anchor,
    required this.selectedDate,
    required this.availability,
    required this.onDateSelected,
  });

  final DateTime anchor;
  final DateTime? selectedDate;
  final WeeklyAvailability? availability;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final days = WeeklyAvailability.buildWeekDays(anchor);

    return Row(
      children: days.map((date) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _DayCell(
              date: date,
              selected: _isSameDay(date, selectedDate),
              disabled: !(availability?.isDateBookable(date) ?? false),
              noAvailability: availability != null &&
                  !availability!.hasAvailabilityOnDate(date) &&
                  !_isPast(date),
              compact: true,
              onTap: () => onDateSelected(date),
            ),
          ),
        );
      }).toList(),
    );
  }

  bool _isPast(DateTime date) {
    final today = DateTime.now();
    final norm = DateTime(date.year, date.month, date.day);
    final todayNorm = DateTime(today.year, today.month, today.day);
    return norm.isBefore(todayNorm);
  }

  bool _isSameDay(DateTime a, DateTime? b) {
    if (b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.selected,
    required this.disabled,
    required this.noAvailability,
    required this.onTap,
    this.compact = false,
  });

  final DateTime date;
  final bool selected;
  final bool disabled;
  final bool noAvailability;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isToday = WeeklyAvailability.formatDateLabel(date).startsWith('Today');

    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Opacity(
        opacity: disabled ? 0.35 : 1,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: compact ? 10 : 8),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary
                : noAvailability
                    ? AppColors.grey.withValues(alpha: 0.08)
                    : AppColors.white,
            borderRadius: BorderRadius.circular(compact ? 12 : 14),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : isToday
                      ? AppColors.primary.withValues(alpha: 0.5)
                      : AppColors.lightBlue,
              width: isToday && !selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!compact)
                Text(
                  WeeklyAvailability.weekdayShort[date.weekday - 1],
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: selected ? AppColors.white : AppColors.grey,
                  ),
                ),
              if (!compact) const SizedBox(height: 2),
              Text(
                '${date.day}',
                style: GoogleFonts.poppins(
                  fontSize: compact ? 15 : 16,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.white : AppColors.dark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScheduleTimeSlotGrid extends StatelessWidget {
  const ScheduleTimeSlotGrid({
    super.key,
    required this.slots,
    required this.selectedTime,
    required this.selectedDate,
    required this.availability,
    required this.onTimeSelected,
    required this.doctorName,
    this.use24Hour = true,
  });

  final List<TimeOfDay> slots;
  final TimeOfDay? selectedTime;
  final DateTime selectedDate;
  final WeeklyAvailability availability;
  final ValueChanged<TimeOfDay> onTimeSelected;
  final String doctorName;
  final bool use24Hour;

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.lightBlue),
        ),
        child: Text(
          '$doctorName has no bookable slots on this day — please pick another date',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.grey,
            height: 1.45,
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: slots.map((slot) {
        final label = use24Hour
            ? WeeklyAvailability.formatTime24h(slot)
            : WeeklyAvailability.formatTime12h(slot);
        final booked = availability.isSlotBooked(selectedDate, slot);
        final selected = selectedTime == slot;

        return GestureDetector(
          onTap: booked ? null : () => onTimeSelected(slot),
          child: Opacity(
            opacity: booked ? 0.45 : 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: booked
                    ? AppColors.grey.withValues(alpha: 0.08)
                    : selected
                        ? AppColors.primary
                        : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: booked
                      ? AppColors.lightBlue
                      : selected
                          ? AppColors.primary
                          : AppColors.lightBlue,
                ),
              ),
              child: Text(
                booked ? '$label · Booked' : label,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: booked
                      ? AppColors.grey
                      : selected
                          ? AppColors.white
                          : AppColors.dark,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class WeeklyScheduleSummary extends StatelessWidget {
  const WeeklyScheduleSummary({super.key, required this.availability});

  final WeeklyAvailability availability;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightBlue.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightBlue),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly schedule (24h)',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 8),
          ..._weeklyLines(),
        ],
      ),
    );
  }

  List<Widget> _weeklyLines() {
    final widgets = <Widget>[];
    for (var day = 1; day <= 7; day++) {
      final blocks = availability.weekdaySlots[day];
      final dayLabel = WeeklyAvailability.weekdayFull[day - 1];
      if (blocks == null || blocks.isEmpty) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '$dayLabel: Off',
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey),
            ),
          ),
        );
        continue;
      }
      final hours = blocks
          .map(
            (b) =>
                '${b.startTime}–${b.endTime} (${b.slotDurationMinutes} min slots)',
          )
          .join(', ');
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            '$dayLabel: $hours',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.dark.withValues(alpha: 0.85),
              height: 1.35,
            ),
          ),
        ),
      );
    }
    return widgets;
  }
}
