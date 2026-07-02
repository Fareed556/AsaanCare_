import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../models/appointment.dart';
import '../../repositories/local_appointments_repository.dart';
import '../../routes/app_routes.dart';
import '../../screens/appointments/appointment_detail_screen.dart';
import '../../theme/app_colors.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/doctors/doctor_mini_card.dart';
import '../../models/doctor.dart';
import '../../models/doctor_schedule.dart';
import '../../repositories/local_schedule_repository.dart';
import '../../repositories/schedule_repository.dart';
import '../../widgets/auth_success_overlay.dart';
import '../../widgets/doctors/schedule_calendar.dart';

enum _ConsultationType { inPerson, online }

class BookAppointmentScreen extends StatefulWidget {
  BookAppointmentScreen({
    super.key,
    required this.doctor,
    ScheduleRepository? scheduleRepository,
  }) : scheduleRepository = scheduleRepository ?? LocalScheduleRepository();

  final Doctor doctor;
  final ScheduleRepository scheduleRepository;

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  late DateTime _focusedMonth;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  _ConsultationType? _consultationType;
  WeeklyAvailability? _availability;
  bool _loadingSchedule = true;
  ScheduleCalendarMode _calendarMode = ScheduleCalendarMode.month;
  final _reasonController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    if (widget.doctor.supportsInClinic) {
      _consultationType = _ConsultationType.inPerson;
    } else if (widget.doctor.supportsVideoConsult) {
      _consultationType = _ConsultationType.online;
    }
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    final schedule = await widget.scheduleRepository.getSchedule(widget.doctor.id);
    if (!mounted) return;
    setState(() {
      _availability = schedule;
      _loadingSchedule = false;
      _selectedDate = _firstSelectableDateInMonth(_focusedMonth);
      _selectedTime = _firstAvailableSlot(_selectedDate);
    });
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool get _canConfirm =>
      _selectedDate != null &&
      _selectedTime != null &&
      _consultationType != null &&
      !_loadingSchedule;

  List<DateTime> get _monthDays {
    final first = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final nextMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1, 1);
    final days = <DateTime>[];
    for (var day = first;
        day.isBefore(nextMonth);
        day = day.add(const Duration(days: 1))) {
      days.add(day);
    }
    return days;
  }

  List<TimeOfDay> get _slotsForSelectedDate {
    if (_availability == null || _selectedDate == null) return [];
    return _availability!.generateBookableSlotsForDate(_selectedDate!);
  }

  DateTime? _firstSelectableDateInMonth(DateTime month) {
    final now = DateTime.now();
    for (final date in _monthDays) {
      if (_isPastDate(date)) continue;
      if (_hasAvailability(date)) return date;
    }
    if (month.year == now.year && month.month == now.month) {
      return DateTime(now.year, now.month, now.day);
    }
    return null;
  }

  TimeOfDay? _firstAvailableSlot(DateTime? date) {
    if (date == null || _availability == null) return null;
    final slots = _availability!.generateBookableSlotsForDate(date);
    for (final slot in slots) {
      if (!_availability!.isSlotBooked(date, slot)) return slot;
    }
    return null;
  }

  bool _hasAvailability(DateTime date) {
    if (_availability == null) return false;
    return _availability!.generateBookableSlotsForDate(date).isNotEmpty;
  }

  void _shiftCalendar(int delta) {
    setState(() {
      if (_calendarMode == ScheduleCalendarMode.month) {
        _focusedMonth =
            DateTime(_focusedMonth.year, _focusedMonth.month + delta);
        _selectedDate = _firstSelectableDateInMonth(_focusedMonth);
      } else {
        final base = _selectedDate ?? DateTime.now();
        _selectedDate = DateTime(base.year, base.month, base.day + delta * 7);
        _focusedMonth = DateTime(_selectedDate!.year, _selectedDate!.month);
      }
      _selectedTime = _firstAvailableSlot(_selectedDate);
    });
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = date;
      _focusedMonth = DateTime(date.year, date.month);
      _selectedTime = _firstAvailableSlot(date);
    });
  }

  bool _isPastDate(DateTime date) {
    final today = DateTime.now();
    final normalized = DateTime(date.year, date.month, date.day);
    final todayNorm = DateTime(today.year, today.month, today.day);
    return normalized.isBefore(todayNorm);
  }

  Future<void> _confirmBooking() async {
    if (!_canConfirm) return;

    final date = _selectedDate!;
    final time = _selectedTime!;
    final scheduled = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final consultationType =
        _consultationType == _ConsultationType.inPerson
            ? AppointmentConsultationType.clinic
            : AppointmentConsultationType.video;

    try {
      await AuthSuccessOverlay.run(
        context: context,
        task: () async {
          // TODO: Replace Future.delayed with real booking API when backend connected.
          await Future<void>.delayed(const Duration(milliseconds: 1000));
        },
        onComplete: () async {
          final repository = LocalAppointmentsRepository();
          final appointment = await repository.createAppointment(
            Appointment(
              id: 'apt-${DateTime.now().millisecondsSinceEpoch}',
              doctorId: widget.doctor.id,
              scheduledDateTime: scheduled,
              consultationType: consultationType,
              status: AppointmentStatus.confirmed,
              hospitalName: widget.doctor.hospitalName,
              doctor: widget.doctor,
            ),
          );
          if (!mounted) return;
          final navigator = Navigator.of(context);
          navigator.pop();
          navigator.push(
            PageTransitions.smooth(
              AppointmentDetailScreen(appointment: appointment),
              const RouteSettings(name: AppRoutes.appointmentDetail),
            ),
          );
        },
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Booking failed. Please try again.',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;
    final slots = _slotsForSelectedDate;
    final dateKey = _selectedDate == null
        ? 'none'
        : '${_selectedDate!.year}-${_selectedDate!.month}-${_selectedDate!.day}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.dark,
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text(
          'Book Appointment',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Booking summary coming soon',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Iconsax.shopping_cart, color: AppColors.primary),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DoctorMiniCard(doctor: doctor),
                  const SizedBox(height: 22),
                  if (_availability != null) ...[
                    WeeklyScheduleSummary(availability: _availability!),
                    const SizedBox(height: 16),
                  ],
                  const _SectionTitle('Select Date'),
                  const SizedBox(height: 10),
                  ScheduleCalendar(
                    focusedMonth: _focusedMonth,
                    selectedDate: _selectedDate,
                    availability: _availability,
                    mode: _calendarMode,
                    loading: _loadingSchedule,
                    onModeChanged: (mode) =>
                        setState(() => _calendarMode = mode),
                    onMonthShift: _shiftCalendar,
                    onDateSelected: _onDateSelected,
                  ),
                  const SizedBox(height: 22),
                  const _SectionTitle('Select Time (24h)'),
                  const SizedBox(height: 6),
                  if (_selectedDate != null)
                    Text(
                      WeeklyAvailability.formatDateLabel(_selectedDate!),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  const SizedBox(height: 10),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    child: _loadingSchedule
                        ? const SizedBox(
                            key: ValueKey('loading-slots'),
                            height: 48,
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : _selectedDate == null
                            ? const SizedBox.shrink(key: ValueKey('no-date'))
                            : _availability == null
                                ? const SizedBox.shrink()
                                : ScheduleTimeSlotGrid(
                                    key: ValueKey('slots-$dateKey'),
                                    slots: slots,
                                    selectedTime: _selectedTime,
                                    selectedDate: _selectedDate!,
                                    availability: _availability!,
                                    doctorName: doctor.name,
                                    onTimeSelected: (time) =>
                                        setState(() => _selectedTime = time),
                                  ),
                  ),
                  const SizedBox(height: 22),
                  const _SectionTitle('Consultation Type'),
                  const SizedBox(height: 10),
                  if (doctor.supportsInClinic)
                    _ConsultationCard(
                      title: 'In-Person',
                      subtitle: 'Visit at Hospital',
                      icon: Iconsax.hospital,
                      selected: _consultationType == _ConsultationType.inPerson,
                      onTap: () => setState(
                        () => _consultationType = _ConsultationType.inPerson,
                      ),
                    ),
                  if (doctor.supportsInClinic && doctor.supportsVideoConsult)
                    const SizedBox(height: 10),
                  if (doctor.supportsVideoConsult)
                    _ConsultationCard(
                      title: 'Online',
                      subtitle: 'Video Consultation',
                      icon: Iconsax.video,
                      selected: _consultationType == _ConsultationType.online,
                      onTap: () => setState(
                        () => _consultationType = _ConsultationType.online,
                      ),
                    ),
                  const SizedBox(height: 22),
                  const _SectionTitle('Reason for Visit'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _reasonController,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Select or type your symptom',
                      hintStyle: GoogleFonts.poppins(color: AppColors.grey),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.lightBlue),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.lightBlue),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const _SectionTitle('Add Note (Optional)'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteController,
                    maxLines: 3,
                    style: GoogleFonts.poppins(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Type your note here...',
                      hintStyle: GoogleFonts.poppins(color: AppColors.grey),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.lightBlue),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: AppColors.lightBlue),
                      ),
                      contentPadding: const EdgeInsets.all(14),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.dark.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Total Fee',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                        Text(
                          'Rs. ${doctor.consultationFee}',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.dark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _canConfirm
                              ? AppColors.primary
                              : AppColors.grey.withValues(alpha: 0.35),
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        onPressed: _canConfirm ? _confirmBooking : null,
                        child: Text(
                          'Confirm Booking',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.dark,
      ),
    );
  }
}

class _ConsultationCard extends StatelessWidget {
  const _ConsultationCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.lightBlue,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.dark,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle_rounded, color: AppColors.primary)
            else
              Icon(
                Icons.circle_outlined,
                color: AppColors.grey.withValues(alpha: 0.4),
              ),
          ],
        ),
      ),
    );
  }
}
