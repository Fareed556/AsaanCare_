import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/auth/auth_header.dart';
import '../../widgets/auth_success_overlay.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/inputs/auth_text_field.dart';
import '../../widgets/inputs/password_strength_indicator.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  int _shakeTrigger = 0;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (_isLoading) return;
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (password.isEmpty || confirm.isEmpty) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Please fill in both password fields');
      return;
    }
    if (password.length < 8) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Password must be at least 8 characters');
      return;
    }
    if (password != confirm) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Passwords do not match');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await AuthSuccessOverlay.run(
        context: context,
        loadingLabel: 'Updating password...',
        successLabel: 'Password updated',
        task: () async {
          AuthService.instance.resetPassword(password);
        },
        onComplete: () {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.login,
            (route) => false,
            arguments: const {'passwordReset': true},
          );
        },
      );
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StaggeredEntrance(
                index: 0,
                child: AuthHeader(
                  headline: 'Reset Password',
                  subtext: 'Create a new password for your AsaanCare account.',
                ),
              ),
              const SizedBox(height: 28),
              StaggeredEntrance(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AuthTextField(
                      controller: _passwordController,
                      hintText: 'New Password',
                      prefixIcon: Iconsax.lock,
                      obscureText: _obscurePassword,
                      shakeTrigger: _shakeTrigger,
                      suffix: IconButton(
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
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
                    PasswordStrengthIndicator(password: _passwordController.text),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 2,
                child: AuthTextField(
                  controller: _confirmController,
                  hintText: 'Confirm Password',
                  prefixIcon: Iconsax.lock,
                  obscureText: _obscureConfirm,
                  shakeTrigger: _shakeTrigger,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    icon: Icon(
                      _obscureConfirm ? Iconsax.eye_slash : Iconsax.eye,
                      size: 20,
                      color: AppColors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              StaggeredEntrance(
                index: 3,
                child: PrimaryButton(
                  label: 'Update Password',
                  onPressed: _resetPassword,
                  isLoading: _isLoading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
