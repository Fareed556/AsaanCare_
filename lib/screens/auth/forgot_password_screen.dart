import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/auth/auth_header.dart';
import '../../widgets/auth_success_overlay.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/inputs/auth_text_field.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/animations/staggered_entrance.dart';

enum ForgotMethod { phone, email }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  ForgotMethod _method = ForgotMethod.phone;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_isLoading) return;
    if (_method == ForgotMethod.phone) {
      final phone = _phoneController.text.trim();
      if (phone.isEmpty) {
        _showMessage('Please enter your phone number');
        return;
      }
      if (!AuthService.instance.accountExistsByPhone(phone)) {
        _showMessage('No verified account found with this phone number');
        return;
      }
      await _sendCodeAndNavigate(
        phone: phone,
        email: AuthService.instance.registeredEmail ?? '',
      );
      return;
    }

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showMessage('Please enter your email address');
      return;
    }
    if (!AuthService.instance.accountExistsByEmail(email)) {
      _showMessage('No verified account found with this email');
      return;
    }
    await _sendCodeAndNavigate(
      phone: AuthService.instance.registeredPhone ?? '',
      email: email,
    );
  }

  Future<void> _sendCodeAndNavigate({
    required String phone,
    required String email,
  }) async {
    setState(() => _isLoading = true);
    try {
      await AuthSuccessOverlay.run(
        context: context,
        loadingLabel: 'Sending code...',
        successLabel: 'Code sent',
        task: () async {
          AuthService.instance.issueOtp();
        },
        onComplete: () {
          Navigator.pushNamed(
            context,
            AppRoutes.otpVerify,
            arguments: OtpVerifyArgs(
              phone: phone,
              email: email,
              purpose: OtpPurpose.forgotPassword,
            ),
          );
        },
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    AppSnackBar.error(context, message);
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
              const StaggeredEntrance(
                index: 0,
                child: AuthHeader(
                headline: 'Forgot Password',
                subtext:
                    'Enter your registered phone or email to receive a reset code.',
                ),
              ),
              const SizedBox(height: 24),
              StaggeredEntrance(
                index: 1,
                child: Row(
                children: [
                  _MethodChip(
                    label: 'Phone',
                    selected: _method == ForgotMethod.phone,
                    onTap: () => setState(() => _method = ForgotMethod.phone),
                  ),
                  const SizedBox(width: 10),
                  _MethodChip(
                    label: 'Email',
                    selected: _method == ForgotMethod.email,
                    onTap: () => setState(() => _method = ForgotMethod.email),
                  ),
                ],
              ),
              ),
              const SizedBox(height: 20),
              StaggeredEntrance(
                index: 2,
                child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.04, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: _method == ForgotMethod.phone
                    ? PhoneAuthTextField(
                        key: const ValueKey('phone'),
                        controller: _phoneController,
                      )
                    : AuthTextField(
                        key: const ValueKey('email'),
                        controller: _emailController,
                        hintText: 'Email Address',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
              ),
              ),
              const SizedBox(height: 24),
              StaggeredEntrance(
                index: 3,
                child: PrimaryButton(
                  label: 'Send Code',
                  onPressed: _continue,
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
