import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../theme/app_colors.dart';
import '../common/shake_widget.dart';
import 'country_code_selector.dart';

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.labelText,
    this.prefixIcon,
    this.prefix,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
    this.focusNode,
    this.shakeTrigger = 0,
  });

  final TextEditingController controller;
  final String hintText;
  final String? labelText;
  final IconData? prefixIcon;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscureText;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final int shakeTrigger;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late final FocusNode _focusNode;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChanged);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller.text.isNotEmpty;
    final showLabel = _focused || hasText;
    final label = widget.labelText ?? widget.hintText;

    return ShakeTrigger(
      trigger: widget.shakeTrigger,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: _focused
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focusNode,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              validator: widget.validator,
              textInputAction: widget.textInputAction,
              onFieldSubmitted: widget.onFieldSubmitted,
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.dark,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                labelText: showLabel ? label : null,
                hintText: showLabel ? null : widget.hintText,
                floatingLabelBehavior: FloatingLabelBehavior.auto,
                labelStyle: GoogleFonts.poppins(
                  fontSize: 12,
                  color: _focused ? AppColors.primary : AppColors.grey,
                ),
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.grey.withValues(alpha: 0.7),
                ),
                filled: true,
                fillColor: AppColors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                prefixIcon: widget.prefix ??
                    (widget.prefixIcon != null
                        ? Icon(widget.prefixIcon,
                            color: AppColors.grey, size: 20)
                        : null),
                prefixIconConstraints: widget.prefix != null
                    ? const BoxConstraints(minWidth: 96, minHeight: 48)
                    : null,
                suffix: widget.suffix,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.lightBlue),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.lightBlue),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.5),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.danger),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PhoneAuthTextField extends StatefulWidget {
  const PhoneAuthTextField({
    super.key,
    required this.controller,
    this.onCountryChanged,
    this.initialCountry,
    this.shakeTrigger = 0,
  });

  final TextEditingController controller;
  final ValueChanged<Country>? onCountryChanged;
  final Country? initialCountry;
  final int shakeTrigger;

  @override
  State<PhoneAuthTextField> createState() => _PhoneAuthTextFieldState();
}

class _PhoneAuthTextFieldState extends State<PhoneAuthTextField> {
  late Country _country;

  @override
  void initState() {
    super.initState();
    _country = widget.initialCountry ?? CountryCodeSelector.defaultCountry();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.initialCountry == null) {
        final detected = await detectCountryCode();
        if (mounted) setState(() => _country = detected);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      controller: widget.controller,
      hintText: 'Phone Number',
      labelText: 'Phone Number',
      keyboardType: TextInputType.phone,
      shakeTrigger: widget.shakeTrigger,
      prefix: Padding(
        padding: const EdgeInsets.only(left: 10, right: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Iconsax.call, color: AppColors.grey, size: 20),
            const SizedBox(width: 6),
            CountryCodeSelector(
              country: _country,
              onChanged: (country) {
                setState(() => _country = country);
                widget.onCountryChanged?.call(country);
              },
            ),
            Container(
              width: 1,
              height: 22,
              margin: const EdgeInsets.only(left: 6),
              color: AppColors.lightBlue,
            ),
          ],
        ),
      ),
    );
  }

  String get dialCode => '+${_country.phoneCode}';
}
