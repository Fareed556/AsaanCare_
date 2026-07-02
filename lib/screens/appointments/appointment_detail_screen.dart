import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../models/appointment.dart';
import '../../repositories/local_appointments_repository.dart';
import '../../theme/app_colors.dart';
import '../../utils/appointment_join_utils.dart';
import '../../utils/date_time_format.dart';
import '../../widgets/appointments/appointment_status_chip.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/consultation/join_call_button.dart';
import '../../widgets/doctors/doctor_mini_card.dart';

class AppointmentDetailScreen extends StatefulWidget {
  AppointmentDetailScreen({
    super.key,
    required this.appointment,
    LocalAppointmentsRepository? repository,
  }) : repository = repository ?? LocalAppointmentsRepository();

  final Appointment appointment;
  final LocalAppointmentsRepository repository;

  @override
  State<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState extends State<AppointmentDetailScreen> {
  late Appointment _appointment;
  Timer? _joinWindowTimer;

  @override
  void initState() {
    super.initState();
    _appointment =
        widget.repository.findById(widget.appointment.id) ?? widget.appointment;
    _joinWindowTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _joinWindowTimer?.cancel();
    super.dispose();
  }

  AppointmentStatus get _effectiveStatus {
    if (_appointment.status == AppointmentStatus.confirmed ||
        _appointment.status == AppointmentStatus.pending) {
      final availability =
          AppointmentJoinUtils.joinAvailability(_appointment);
      if (availability == JoinCallAvailability.missed) {
        return AppointmentStatus.missed;
      }
    }
    return _appointment.status;
  }

  String get _statusLabel {
    switch (_effectiveStatus) {
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.missed:
        return 'Missed';
    }
  }

  String get _consultationLabel {
    switch (_appointment.consultationType) {
      case AppointmentConsultationType.clinic:
        return 'In-Person';
      case AppointmentConsultationType.video:
        return 'Video Consultation';
      case AppointmentConsultationType.audio:
        return 'Audio Consultation';
      case AppointmentConsultationType.chat:
        return 'Chat Consultation';
    }
  }

  Future<void> _cancelAppointment() async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Cancel Appointment?',
      message: 'Are you sure you want to cancel this appointment?',
      confirmLabel: 'Cancel',
      cancelLabel: 'Keep',
      isDestructive: true,
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _appointment = _appointment.copyWith(
        status: AppointmentStatus.cancelled,
      );
    });
    widget.repository.updateAppointment(_appointment);
    AppSnackBar.success(context, 'Appointment cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final doctor = _appointment.doctor;
    if (doctor == null) {
      return Scaffold(
        body: Center(
          child: Text(
            'Doctor not found',
            style: GoogleFonts.poppins(color: AppColors.grey),
          ),
        ),
      );
    }

    final showJoin = _appointment.isTelemedicine &&
        (_effectiveStatus == AppointmentStatus.confirmed ||
            _effectiveStatus == AppointmentStatus.pending);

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
          'Appointment Detail',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DoctorMiniCard(doctor: doctor),
                  const SizedBox(height: 20),
                  _DetailTile(
                    icon: Iconsax.calendar,
                    label: 'Date & Time',
                    value: formatDateTimeShort(_appointment.scheduledDateTime),
                  ),
                  const SizedBox(height: 12),
                  _DetailTile(
                    icon: Iconsax.video,
                    label: 'Consultation Type',
                    value: _consultationLabel,
                  ),
                  const SizedBox(height: 12),
                  _DetailTile(
                    icon: Iconsax.location,
                    label: 'Hospital',
                    value: _appointment.hospitalName,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        'Status',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.dark,
                        ),
                      ),
                      const Spacer(),
                      AppointmentStatusChip(status: _statusLabel),
                    ],
                  ),
                  if (showJoin) ...[
                    const SizedBox(height: 24),
                    JoinCallButton(appointment: _appointment),
                  ],
                ],
              ),
            ),
          ),
          if (_effectiveStatus == AppointmentStatus.confirmed ||
              _effectiveStatus == AppointmentStatus.pending)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    onPressed: _cancelAppointment,
                    child: Text(
                      'Cancel Appointment',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.lightBlue),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
