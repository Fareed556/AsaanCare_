import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../models/doctor.dart';
import '../../theme/app_colors.dart';
import '../common/doctor_avatar.dart';
import '../common/scale_tap.dart';
import 'availability_chip.dart';

class DoctorListCard extends StatefulWidget {
  const DoctorListCard({
    super.key,
    required this.doctor,
    required this.onFavoriteToggle,
    this.onTap,
  });

  final Doctor doctor;
  final VoidCallback onFavoriteToggle;
  final VoidCallback? onTap;

  @override
  State<DoctorListCard> createState() => _DoctorListCardState();
}

class _DoctorListCardState extends State<DoctorListCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      lowerBound: 0.85,
      upperBound: 1.0,
    )..value = 1.0;
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _onFavoriteTap() {
    _bounce.reverse().then((_) => _bounce.forward());
    widget.onFavoriteToggle();
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return RepaintBoundary(
      child: ScaleTap(
        onTap: widget.onTap,
        child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DoctorAvatar(
              imageUrl: doctor.imageUrl,
              size: 72,
              borderRadius: BorderRadius.circular(12),
              heroTag: 'doctor-${doctor.id}',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          doctor.name,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                      ScaleTransition(
                        scale: _bounce,
                        child: GestureDetector(
                          onTap: _onFavoriteTap,
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: Center(
                              child: Icon(
                                doctor.isFavorite
                                    ? Iconsax.heart5
                                    : Iconsax.heart,
                                size: 20,
                                color: doctor.isFavorite
                                    ? Colors.redAccent
                                    : AppColors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    doctor.specialty,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    doctor.qualification,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.grey,
                    ),
                  ),
                  Text(
                    '${doctor.yearsExperience}+ Years Exp.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 16, color: Color(0xFFFFB800)),
                      const SizedBox(width: 4),
                      Text(
                        '${doctor.rating} (${doctor.reviewCount})',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.dark,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Rs. ${doctor.consultationFee}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.dark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: AvailabilityChip(availability: doctor.availability),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
