import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../theme/app_colors.dart';

class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({
    super.key,
    required this.recommendationPercent,
    required this.rating,
    required this.reviewCount,
    required this.patientCount,
    this.animationDuration = const Duration(milliseconds: 900),
  });

  final int recommendationPercent;
  final double rating;
  final int reviewCount;
  final int patientCount;
  final Duration animationDuration;

  static String _formatPatientCount(int count) {
    if (count >= 1000) {
      final thousands = count / 1000;
      if (count % 1000 == 0) {
        return '${count ~/ 1000}K+';
      }
      final text = thousands.toStringAsFixed(1);
      return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}K+';
    }
    return '$count+';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.lightBlue),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _AnimatedStatColumn(
                duration: animationDuration,
                tween: Tween<double>(
                  begin: 0,
                  end: recommendationPercent.toDouble(),
                ),
                valueBuilder: (value) => '${value.round()}%',
                label: 'Recommendation',
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.lightBlue),
            Expanded(
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: rating),
                    duration: animationDuration,
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            value.toStringAsFixed(1),
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Iconsax.star1,
                            size: 14,
                            color: AppColors.amber,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '($reviewCount Reviews)',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 1, color: AppColors.lightBlue),
            Expanded(
              child: _AnimatedStatColumn(
                duration: animationDuration,
                tween: Tween<double>(
                  begin: 0,
                  end: patientCount.toDouble(),
                ),
                valueBuilder: (value) => _formatPatientCount(value.round()),
                label: 'Patients Treated',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedStatColumn extends StatelessWidget {
  const _AnimatedStatColumn({
    required this.duration,
    required this.tween,
    required this.valueBuilder,
    required this.label,
  });

  final Duration duration;
  final Tween<double> tween;
  final String Function(double value) valueBuilder;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: tween,
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return Column(
          children: [
            Text(
              valueBuilder(value),
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}
