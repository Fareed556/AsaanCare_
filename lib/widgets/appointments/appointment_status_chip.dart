import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';

class AppointmentStatusChip extends StatelessWidget {
  const AppointmentStatusChip({super.key, required this.status});

  final String status;

  factory AppointmentStatusChip.fromLabel(String label) {
    return AppointmentStatusChip(status: label);
  }

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;

    switch (status.toLowerCase()) {
      case 'confirmed':
        bg = AppColors.green.withValues(alpha: 0.12);
        fg = AppColors.green;
      case 'pending':
        bg = AppColors.warningBg;
        fg = AppColors.warning;
      case 'cancelled':
        bg = AppColors.grey.withValues(alpha: 0.12);
        fg = AppColors.grey;
      case 'completed':
        bg = AppColors.lightBlue;
        fg = AppColors.primary;
      case 'missed':
        bg = Colors.redAccent.withValues(alpha: 0.12);
        fg = Colors.redAccent;
      default:
        bg = AppColors.lightBlue;
        fg = AppColors.primary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
