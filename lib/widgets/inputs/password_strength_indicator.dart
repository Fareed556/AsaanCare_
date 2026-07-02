import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';

enum PasswordStrength { weak, fair, good, strong }

PasswordStrength evaluatePasswordStrength(String password) {
  if (password.isEmpty) return PasswordStrength.weak;
  var score = 0;
  if (password.length >= 8) score++;
  if (password.length >= 12) score++;
  if (RegExp(r'[A-Z]').hasMatch(password)) score++;
  if (RegExp(r'[0-9]').hasMatch(password)) score++;
  if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) score++;
  if (score <= 1) return PasswordStrength.weak;
  if (score == 2) return PasswordStrength.fair;
  if (score == 3) return PasswordStrength.good;
  return PasswordStrength.strong;
}

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({
    super.key,
    required this.password,
  });

  final String password;

  Color _colorFor(PasswordStrength strength) {
    return switch (strength) {
      PasswordStrength.weak => AppColors.grey,
      PasswordStrength.fair => AppColors.warning,
      PasswordStrength.good => AppColors.primary,
      PasswordStrength.strong => AppColors.green,
    };
  }

  int _filledSegments(PasswordStrength strength) {
    return switch (strength) {
      PasswordStrength.weak => 1,
      PasswordStrength.fair => 2,
      PasswordStrength.good => 3,
      PasswordStrength.strong => 4,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final strength = evaluatePasswordStrength(password);
    final filled = _filledSegments(strength);
    final color = _colorFor(strength);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(4, (index) {
              final active = index < filled;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: EdgeInsets.only(right: index < 3 ? 6 : 0),
                  height: 4,
                  decoration: BoxDecoration(
                    color: active ? color : AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 4),
          Text(
            switch (strength) {
              PasswordStrength.weak => 'Weak password',
              PasswordStrength.fair => 'Fair password',
              PasswordStrength.good => 'Good password',
              PasswordStrength.strong => 'Strong password',
            },
            style: GoogleFonts.poppins(fontSize: 11, color: color),
          ),
        ],
      ),
    );
  }
}
