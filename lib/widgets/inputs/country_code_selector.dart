import 'dart:io' show Platform;

import 'package:country_picker/country_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';

/// Dial code selector styled to match [AuthTextField] prefix.
class CountryCodeSelector extends StatelessWidget {
  const CountryCodeSelector({
    super.key,
    required this.country,
    required this.onChanged,
  });

  final Country country;
  final ValueChanged<Country> onChanged;

  static Country defaultCountry() {
    try {
      final locale = Platform.localeName;
      final parts = locale.split('_');
      if (parts.length >= 2) {
        return Country.parse(parts.last);
      }
    } catch (_) {}
    return Country.parse('PK');
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          showCountryPicker(
            context: context,
            showPhoneCode: true,
            countryListTheme: CountryListThemeData(
              borderRadius: BorderRadius.circular(14),
              inputDecoration: InputDecoration(
                hintText: 'Search country',
                prefixIcon: const Icon(Icons.search, color: AppColors.grey),
              ),
            ),
            onSelect: onChanged,
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                country.flagEmoji,
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(width: 4),
              Text(
                '+${country.phoneCode}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark,
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: AppColors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resolves country from device locale; falls back to Pakistan (+92).
Future<Country> detectCountryCode() async {
  if (kIsWeb) return Country.parse('PK');
  try {
    final locale = Platform.localeName;
    final parts = locale.split('_');
    if (parts.length >= 2) {
      return Country.parse(parts.last);
    }
  } catch (_) {}
  return Country.parse('PK');
}
