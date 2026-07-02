import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.headline,
    required this.subtext,
  });

  final String headline;
  final String subtext;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.dark,
        ),
        const SizedBox(height: 16),
        Text(
          'AsaanCare',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 24,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          headline,
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppColors.dark,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtext,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.grey,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
