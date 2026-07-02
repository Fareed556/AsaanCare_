import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/user_profile_store.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/auth/auth_header.dart';
import '../../widgets/auth/social_auth_section.dart';
import '../../widgets/auth_success_overlay.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/inputs/auth_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscurePassword = true;
  bool _isLoading = false;
  int _shakeTrigger = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map && args['verified'] == true) {
        AppSnackBar.success(context, 'Account verified! You can now log in.');
      } else if (args is Map && args['passwordReset'] == true) {
        AppSnackBar.success(
          context,
          'Password updated! Log in with your new password.',
        );
      }
    });
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_identifierController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      setState(() => _shakeTrigger++);
      AppSnackBar.error(context, 'Please enter email/phone and password');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await AuthSuccessOverlay.run(
        context: context,
        loadingLabel: 'Signing you in...',
        successLabel: 'Welcome back!',
        task: () async {
          final success = AuthService.instance.login(
            _identifierController.text,
            _passwordController.text,
          );
          if (!success) throw Exception('invalid credentials');
          await UserProfileStore.instance.ensureProfileForLogin(
            _identifierController.text,
          );
        },
        onComplete: () {
          Navigator.pushReplacementNamed(context, AppRoutes.home);
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _shakeTrigger++);
      AppSnackBar.error(
        context,
        'Invalid credentials or account not verified. Please register first.',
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
                  headline: 'Welcome Back',
                  subtext:
                      'Sign in to continue managing your health with trusted doctors.',
                ),
              ),
              const SizedBox(height: 28),
              StaggeredEntrance(
                index: 1,
                child: AuthTextField(
                  controller: _identifierController,
                  hintText: 'Email or Phone Number',
                  prefixIcon: Iconsax.sms,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                  shakeTrigger: _shakeTrigger,
                ),
              ),
              const SizedBox(height: 14),
              StaggeredEntrance(
                index: 2,
                child: AuthTextField(
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  hintText: 'Password',
                  prefixIcon: Iconsax.lock,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _login(),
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
              ),
              const SizedBox(height: 10),
              StaggeredEntrance(
                index: 3,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.forgotPassword);
                    },
                    child: Text(
                      'Forgot Password?',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              StaggeredEntrance(
                index: 4,
                child: PrimaryButton(
                  label: 'Login',
                  isLoading: _isLoading,
                  onPressed: _login,
                ),
              ),
              const SizedBox(height: 24),
              const StaggeredEntrance(index: 5, child: SocialAuthSection()),
              const SizedBox(height: 24),
              StaggeredEntrance(
                index: 6,
                child: Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.signup),
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.grey,
                        ),
                        children: [
                          const TextSpan(text: "Don't have an account? "),
                          TextSpan(
                            text: 'Register',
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
    );
  }
}
