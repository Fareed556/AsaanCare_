import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../models/appointment.dart';
import '../../theme/app_colors.dart';
import '../../utils/appointment_join_utils.dart';
import '../../widgets/appointments/appointment_status_chip.dart';
import '../../widgets/consultation/join_call_button.dart';
import '../common/doctor_avatar.dart';

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.appointment,
    required this.onTap,
  });

  final Appointment appointment;
  final VoidCallback onTap;

  String get _timeLabel {
    final dt = appointment.dateTime;
    final hour = dt.hour > 12 ? dt.hour - 12 : dt.hour;
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    final displayHour = hour == 0 ? 12 : hour;
    return '$displayHour:$minute $period';
  }

  AppointmentStatus get _effectiveStatus {
    if (appointment.status == AppointmentStatus.confirmed ||
        appointment.status == AppointmentStatus.pending) {
      final availability =
          AppointmentJoinUtils.joinAvailability(appointment);
      if (availability == JoinCallAvailability.missed) {
        return AppointmentStatus.missed;
      }
    }
    return appointment.status;
  }

  String get _displayStatusLabel {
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

  bool get _showJoinButton {
    return appointment.isTelemedicine &&
        (_effectiveStatus == AppointmentStatus.confirmed ||
            _effectiveStatus == AppointmentStatus.pending);
  }

  @override
  Widget build(BuildContext context) {
    final doctor = appointment.doctor;
    if (doctor == null) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.vertical(
                top: const Radius.circular(16),
                bottom: Radius.circular(_showJoinButton ? 0 : 16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    DoctorAvatar(imageUrl: doctor.imageUrl, size: 56),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctor.name,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.dark,
                            ),
                          ),
                          Text(
                            doctor.specialty,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: AppColors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Iconsax.location,
                                  size: 14, color: AppColors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  appointment.hospitalName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.grey,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            const Icon(Iconsax.clock,
                                size: 14, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text(
                              _timeLabel,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.dark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        AppointmentStatusChip(status: _displayStatusLabel),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_showJoinButton)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: JoinCallButton(appointment: appointment, compact: true),
            ),
        ],
      ),
    );
  }
}
