import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/user_profile_store.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/auth/auth_header.dart';
import '../../widgets/auth_success_overlay.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/inputs/otp_pin_field.dart';

enum OtpMethod { phone, email }

class OtpVerifyScreen extends StatefulWidget {
  const OtpVerifyScreen({
    super.key,
    required this.phone,
    required this.email,
    this.purpose = OtpPurpose.registration,
    this.dialCode = '+92',
  });

  final String phone;
  final String email;
  final OtpPurpose purpose;
  final String dialCode;

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  late OtpMethod _method;
  String _otp = '';
  int _shakeTrigger = 0;
  int _resendSeconds = 60;
  bool _isVerifying = false;
  Timer? _resendTimer;

  bool get _isForgotPassword => widget.purpose == OtpPurpose.forgotPassword;

  @override
  void initState() {
    super.initState();
    _method = widget.phone.isNotEmpty ? OtpMethod.phone : OtpMethod.email;
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  String get _destination {
    return _method == OtpMethod.phone
        ? '${widget.dialCode} ${widget.phone}'
        : widget.email;
  }

  void _verify([String? code]) {
    if (_isVerifying) return;
    final otp = code ?? _otp;
    if (otp.length != 6) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Please enter the 6-digit verification code');
      return;
    }

    if (!AuthService.instance.verifyOtp(otp)) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Invalid verification code. Please try again.');
      return;
    }

    unawaited(_runVerifiedFlow());
  }

  Future<void> _runVerifiedFlow() async {
    setState(() => _isVerifying = true);
    try {
      await AuthSuccessOverlay.run(
        context: context,
        loadingLabel: 'Verifying code...',
        successLabel: 'Verified',
        task: () async {
          if (_isForgotPassword) return;
          AuthService.instance.markVerified();
          await UserProfileStore.instance.seedFromRegistration(
            AuthService.instance,
          );
        },
        onComplete: () {
          if (_isForgotPassword) {
            Navigator.pushNamed(context, AppRoutes.resetPassword);
            return;
          }
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.login,
            (route) => false,
            arguments: const {'verified': true},
          );
        },
      );
    } catch (_) {
      if (mounted) AppSnackBar.error(context, 'Verification failed');
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  void _resend() {
    if (_resendSeconds > 0) return;
    AuthService.instance.issueOtp();
    AppSnackBar.success(context, 'Verification code resent');
    _startResendTimer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
              StaggeredEntrance(
                index: 0,
                child: AuthHeader(
                  headline: _isForgotPassword ? 'Reset Code' : 'Verify Code',
                  subtext: _isForgotPassword
                      ? 'Enter the code to reset your password.'
                      : 'Enter the 6-digit code sent to your selected contact method.',
                ),
              ),
              const SizedBox(height: 24),
              if (!_isForgotPassword)
                StaggeredEntrance(
                  index: 1,
                  child: Row(
                    children: [
                      _MethodChip(
                        label: 'Phone',
                        selected: _method == OtpMethod.phone,
                        onTap: () => setState(() => _method = OtpMethod.phone),
                      ),
                      const SizedBox(width: 10),
                      _MethodChip(
                        label: 'Email',
                        selected: _method == OtpMethod.email,
                        onTap: () => setState(() => _method = OtpMethod.email),
                      ),
                    ],
                  ),
                ),
              if (!_isForgotPassword) const SizedBox(height: 16),
              StaggeredEntrance(
                index: 2,
                child: Text(
                  'Code sent to',
                  style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey),
                ),
              ),
              const SizedBox(height: 4),
              StaggeredEntrance(
                index: 2,
                child: Text(
                  _destination,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dark,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              StaggeredEntrance(
                index: 3,
                child: SizedBox(
                  width: double.infinity,
                  child: OtpPinField(
                    shakeTrigger: _shakeTrigger,
                    onChanged: (value) => _otp = value,
                    onCompleted: _verify,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 4,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: AnimatedOpacity(
                    opacity: _resendSeconds > 0 ? 0.6 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: GestureDetector(
                      onTap: _resend,
                      child: Text(
                        _resendSeconds > 0
                            ? 'Resend in ${_resendSeconds}s'
                            : 'Resend Code',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              StaggeredEntrance(
                index: 5,
                child: PrimaryButton(
                  label: _isForgotPassword ? 'Continue' : 'Verify',
                  onPressed: () => _verify(),
                  isLoading: _isVerifying,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MethodChip extends StatelessWidget {
  const _MethodChip({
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
