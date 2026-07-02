import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/auth/auth_header.dart';
import '../../widgets/auth/social_auth_section.dart';
import '../../widgets/auth_success_overlay.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/inputs/auth_text_field.dart';
import '../../widgets/inputs/password_strength_indicator.dart';
import '../../widgets/pickers/smooth_date_picker.dart';

enum Gender { male, female, other }

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _dobController = TextEditingController();
  final _formReady = ValueNotifier<bool>(false);

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
  bool _isLoading = false;
  Gender? _selectedGender;
  DateTime? _dateOfBirth;
  int _shakeTrigger = 0;

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void initState() {
    super.initState();
    void updateReady() {
      _formReady.value = _nameController.text.trim().isNotEmpty &&
          _phoneController.text.trim().isNotEmpty &&
          _emailController.text.trim().isNotEmpty &&
          _passwordController.text.trim().isNotEmpty &&
          _confirmPasswordController.text.trim().isNotEmpty &&
          _agreedToTerms;
    }

    for (final controller in [
      _nameController,
      _phoneController,
      _emailController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      controller.addListener(updateReady);
    }
    _passwordController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _dobController.dispose();
    _formReady.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth() async {
    final picked = await showSmoothDatePicker(
      context,
      initialDate: _dateOfBirth ?? DateTime(DateTime.now().year - 25),
    );
    if (picked != null) {
      setState(() {
        _dateOfBirth = picked;
        _dobController.text = _formatDate(picked);
      });
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    return '$day / $month / $year';
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _shakeTrigger++);
      return;
    }

    if (_selectedGender == null) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Please select your gender');
      return;
    }
    if (_dateOfBirth == null) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Please select your date of birth');
      return;
    }
    if (_passwordController.text.length < 8) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Password must be at least 8 characters');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Passwords do not match');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await AuthSuccessOverlay.run(
        context: context,
        loadingLabel: 'Creating account...',
        successLabel: 'Account created',
        task: () async {
          AuthService.instance.saveRegistration(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            gender: _selectedGender!.name,
            dateOfBirth: _dateOfBirth!,
          );
        },
        onComplete: () {
          Navigator.pushNamed(
            context,
            AppRoutes.otpVerify,
            arguments: OtpVerifyArgs(
              phone: _phoneController.text.trim(),
              email: _emailController.text.trim(),
            ),
          );
        },
      );
    } catch (_) {
      if (!mounted) return;
      AppSnackBar.error(context, 'Registration failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            8,
            24,
            MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StaggeredEntrance(
                  index: 0,
                  child: AuthHeader(
                    headline: 'Create Account',
                    subtext:
                        'Join AsaanCare to book appointments and manage your health easily.',
                  ),
                ),
                const SizedBox(height: 24),
                StaggeredEntrance(
                  index: 1,
                  child: AuthTextField(
                    controller: _nameController,
                    hintText: 'Full Name',
                    prefixIcon: Iconsax.user,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter your name' : null,
                    shakeTrigger: _shakeTrigger,
                  ),
                ),
                const SizedBox(height: 14),
                StaggeredEntrance(
                  index: 2,
                  child: PhoneAuthTextField(
                    controller: _phoneController,
                    shakeTrigger: _shakeTrigger,
                  ),
                ),
                const SizedBox(height: 14),
                StaggeredEntrance(
                  index: 3,
                  child: AuthTextField(
                    controller: _emailController,
                    hintText: 'Email',
                    prefixIcon: Iconsax.sms,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Enter email';
                      if (!_emailRegex.hasMatch(v.trim())) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                    shakeTrigger: _shakeTrigger,
                  ),
                ),
                const SizedBox(height: 14),
                StaggeredEntrance(
                  index: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuthTextField(
                        controller: _passwordController,
                        hintText: 'Password',
                        prefixIcon: Iconsax.lock,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        shakeTrigger: _shakeTrigger,
                        suffix: IconButton(
                          onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                          icon: AnimatedRotation(
                            turns: _obscurePassword ? 0 : 0.5,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              _obscurePassword ? Iconsax.eye_slash : Iconsax.eye,
                              size: 20,
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                      ),
                      PasswordStrengthIndicator(
                        password: _passwordController.text,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                StaggeredEntrance(
                  index: 5,
                  child: AuthTextField(
                    controller: _confirmPasswordController,
                    hintText: 'Confirm Password',
                    prefixIcon: Iconsax.lock,
                    obscureText: _obscureConfirmPassword,
                    textInputAction: TextInputAction.done,
                    shakeTrigger: _shakeTrigger,
                    suffix: IconButton(
                      onPressed: () => setState(
                        () => _obscureConfirmPassword = !_obscureConfirmPassword,
                      ),
                      icon: Icon(
                        _obscureConfirmPassword ? Iconsax.eye_slash : Iconsax.eye,
                        size: 20,
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                StaggeredEntrance(
                  index: 6,
                  child: Text(
                    'Gender',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                StaggeredEntrance(
                  index: 6,
                  child: Row(
                    children: [
                      _GenderChip(
                        label: 'Male',
                        selected: _selectedGender == Gender.male,
                        onTap: () => setState(() => _selectedGender = Gender.male),
                      ),
                      const SizedBox(width: 10),
                      _GenderChip(
                        label: 'Female',
                        selected: _selectedGender == Gender.female,
                        onTap: () =>
                            setState(() => _selectedGender = Gender.female),
                      ),
                      const SizedBox(width: 10),
                      _GenderChip(
                        label: 'Other',
                        selected: _selectedGender == Gender.other,
                        onTap: () =>
                            setState(() => _selectedGender = Gender.other),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                StaggeredEntrance(
                  index: 7,
                  child: AuthTextField(
                    controller: _dobController,
                    hintText: 'DD / MM / YYYY',
                    prefixIcon: Iconsax.calendar,
                    readOnly: true,
                    onTap: _pickDateOfBirth,
                  ),
                ),
                const SizedBox(height: 18),
                StaggeredEntrance(
                  index: 8,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _agreedToTerms,
                          activeColor: AppColors.primary,
                          side: BorderSide(
                              color: AppColors.grey.withValues(alpha: 0.5)),
                          onChanged: (value) {
                            setState(() => _agreedToTerms = value ?? false);
                            _formReady.value = _nameController.text
                                    .trim()
                                    .isNotEmpty &&
                                _phoneController.text.trim().isNotEmpty &&
                                _emailController.text.trim().isNotEmpty &&
                                _passwordController.text.trim().isNotEmpty &&
                                _confirmPasswordController.text
                                    .trim()
                                    .isNotEmpty &&
                                (_agreedToTerms);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Wrap(
                          children: [
                            Text(
                              'I agree to the ',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.grey,
                              ),
                            ),
                            Text(
                              'Terms of Service',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              ' and ',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.grey,
                              ),
                            ),
                            Text(
                              'Privacy Policy',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                StaggeredEntrance(
                  index: 9,
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _formReady,
                    builder: (context, ready, _) => PrimaryButton(
                      label: 'Register',
                      enabled: ready,
                      isLoading: _isLoading,
                      onPressed: _register,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const StaggeredEntrance(index: 10, child: SocialAuthSection()),
                const SizedBox(height: 24),
                StaggeredEntrance(
                  index: 11,
                  child: Center(
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, AppRoutes.login),
                      child: RichText(
                        text: TextSpan(
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.grey,
                          ),
                          children: [
                            const TextSpan(text: 'Already have an account? '),
                            TextSpan(
                              text: 'Login',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GenderChip extends StatelessWidget {
  const _GenderChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.lightBlue,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.white : AppColors.dark,
            ),
          ),
        ),
      ),
    );
  }
}
