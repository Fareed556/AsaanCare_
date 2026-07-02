import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../../constants/patient_profile.dart';
import '../../models/user_profile.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/user_profile_store.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/doctor_avatar.dart';
import '../../widgets/inputs/auth_text_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profileStore = UserProfileStore.instance;
  final String _displayName = AuthService.instance.displayName;
  bool _isEditing = false;
  bool _notificationsEnabled = true;
  bool _isSaving = false;

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final profile = _profileStore.profile.value;
    _nameController = TextEditingController(text: profile?.name ?? '');
    _emailController = TextEditingController(text: profile?.email ?? '');
    _phoneController = TextEditingController(text: profile?.phone ?? '');
    _profileStore.profile.addListener(_syncControllersFromProfile);
  }

  @override
  void dispose() {
    _profileStore.profile.removeListener(_syncControllersFromProfile);
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _syncControllersFromProfile() {
    final profile = _profileStore.profile.value;
    if (profile == null || _isEditing) return;
    _nameController.text = profile.name;
    _emailController.text = profile.email;
    _phoneController.text = profile.phone;
    if (mounted) setState(() {});
  }

  void _toggleEdit() {
    final profile = _profileStore.profile.value;
    if (_isEditing) {
      _nameController.text = profile?.name ?? '';
      _emailController.text = profile?.email ?? '';
      _phoneController.text = profile?.phone ?? '';
    }
    setState(() => _isEditing = !_isEditing);
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty || email.isEmpty || phone.isEmpty) {
      AppSnackBar.error(context, 'Please fill in all fields');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final current = _profileStore.profile.value;
      await _profileStore.updateProfile(
        name: name,
        email: email,
        phone: phone,
        avatarUrl: current?.avatarUrl ?? PatientProfile.avatarUrl,
        gender: current?.gender,
        dateOfBirth: current?.dateOfBirth,
      );
      if (!mounted) return;
      setState(() => _isEditing = false);
      AppSnackBar.success(context, 'Profile updated successfully');
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't update profile");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _logout() async {
    await _profileStore.clearActiveProfile();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserProfile?>(
      valueListenable: _profileStore.profile,
      builder: (context, profile, _) {
        return _buildProfile(context, profile);
      },
    );
  }

  Widget _buildProfile(BuildContext context, UserProfile? profile) {
    final displayName = profile?.name ?? _displayName;
    final displayEmail = profile?.email ?? '';
    final displayPhone = profile?.phone ?? '';
    final photoUrl = profile?.avatarUrl ?? PatientProfile.avatarUrl;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Profile',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.dark,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _toggleEdit,
                    child: Text(
                      _isEditing ? 'Cancel' : 'Edit',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: Stack(
                  children: [
                    DoctorAvatar(
                      imageUrl: photoUrl,
                      size: 104,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: () {
                          AppSnackBar.show(
                            context,
                            message: 'Photo change coming soon',
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Iconsax.camera,
                            size: 16,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.03),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _isEditing
                      ? Column(
                          key: const ValueKey('edit'),
                          children: [
                            AuthTextField(
                              controller: _nameController,
                              hintText: 'Full Name',
                              prefixIcon: Iconsax.user,
                            ),
                            const SizedBox(height: 12),
                            AuthTextField(
                              controller: _emailController,
                              hintText: 'Email',
                              prefixIcon: Iconsax.sms,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 12),
                            PhoneAuthTextField(controller: _phoneController),
                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: 'Save',
                              onPressed: _saveProfile,
                              isLoading: _isSaving,
                            ),
                          ],
                        )
                      : Column(
                          key: const ValueKey('view'),
                          children: [
                            _InfoRow(label: 'Name', value: displayName),
                            _InfoRow(label: 'Email', value: displayEmail),
                            _InfoRow(
                              label: 'Phone',
                              value: _formatPhone(displayPhone),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),
              StaggeredEntrance(
                index: 0,
                child: _SettingsTile(
                  icon: Iconsax.notification,
                  title: 'Notifications',
                  trailing: Switch(
                    value: _notificationsEnabled,
                    activeThumbColor: AppColors.white,
                    activeTrackColor: AppColors.primary,
                    onChanged: (value) =>
                        setState(() => _notificationsEnabled = value),
                  ),
                ),
              ),
              StaggeredEntrance(
                index: 1,
                child: _SettingsTile(
                  icon: Iconsax.global,
                  title: 'Language',
                  trailing: Text(
                    'English',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.grey,
                    ),
                  ),
                  onTap: () {
                    AppSnackBar.show(
                      context,
                      message: 'Language picker coming soon',
                    );
                  },
                ),
              ),
              StaggeredEntrance(
                index: 2,
                child: _SettingsTile(
                  icon: Iconsax.logout,
                  title: 'Logout',
                  titleColor: AppColors.danger,
                  onTap: _logout,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatPhone(String phone) {
  if (phone.isEmpty) return 'Not set';
  return phone.startsWith('+') ? phone : '+92 $phone';
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.lightBlue),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.grey),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.dark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.titleColor,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;
  final Color? titleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.lightBlue),
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              onTap: null,
              leading: Icon(icon, color: titleColor ?? AppColors.primary),
              title: Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: titleColor ?? AppColors.dark,
                ),
              ),
              trailing: trailing,
            ),
          ),
        ),
      ),
    );
  }
}
