import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/doctor.dart';
import '../../theme/app_colors.dart';

class AvailabilityChip extends StatelessWidget {
  const AvailabilityChip({super.key, required this.availability});

  final DoctorAvailability availability;

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color bg;
    late final Color fg;

    switch (availability) {
      case DoctorAvailability.availableToday:
        label = 'Available Today';
        bg = AppColors.lightBlue;
        fg = AppColors.primary;
      case DoctorAvailability.availableTomorrow:
        label = 'Available Tomorrow';
        bg = AppColors.warningBg;
        fg = AppColors.warning;
      case DoctorAvailability.busy:
        label = 'Busy';
        bg = AppColors.grey.withValues(alpha: 0.12);
        fg = AppColors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
