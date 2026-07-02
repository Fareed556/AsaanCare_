import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/doctor_avatar.dart';
import 'waiting_room_screen.dart';

class PreCallScreen extends StatefulWidget {
  const PreCallScreen({
    super.key,
    required this.session,
  });

  final ConsultationSessionArgs session;

  @override
  State<PreCallScreen> createState() => _PreCallScreenState();
}

class _PreCallScreenState extends State<PreCallScreen> {
  bool _isVideoMode = true;
  bool _micOn = true;
  bool _cameraOn = true;

  Doctor get _doctor => widget.session.appointment.doctor!;

  String get _modeLabel =>
      _isVideoMode ? 'Video Consultation' : 'Audio Consultation';

  String get _formattedTime {
    final time = widget.session.appointment.scheduledDateTime;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final hour =
        time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '${days[time.weekday - 1]}, ${time.day} ${months[time.month - 1]} • $hour:$minute $period';
  }

  void _enterWaitingRoom() {
    Navigator.push(
      context,
      PageTransitions.smooth(
        WaitingRoomScreen(session: widget.session),
        const RouteSettings(name: AppRoutes.waitingRoom),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _isVideoMode = widget.session.isVideo;
  }

  @override
  Widget build(BuildContext context) {
    final doctor = _doctor;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.dark,
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Join Consultation',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          children: [
            DoctorAvatar(imageUrl: doctor.imageUrl, size: 88),
            const SizedBox(height: 12),
            Text(
              doctor.name,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _modeLabel,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formattedTime,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
            if (widget.session.appointment.consultationType ==
                AppointmentConsultationType.audio) ...[
              const SizedBox(height: 8),
              Text(
                'Audio-only mode',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.grey,
                ),
              ),
            ] else ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: AppColors.lightBlue),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ModeToggle(
                        label: 'Video',
                        icon: Iconsax.video,
                        selected: _isVideoMode,
                        onTap: () => setState(() => _isVideoMode = true),
                      ),
                    ),
                    Expanded(
                      child: _ModeToggle(
                        label: 'Audio',
                        icon: Iconsax.call,
                        selected: !_isVideoMode,
                        onTap: () => setState(() => _isVideoMode = false),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8ECF2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.lightBlue),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isVideoMode ? Iconsax.video : Iconsax.call,
                      size: 48,
                      color: AppColors.grey,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Camera preview will appear here',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ControlToggle(
                  icon: _micOn ? Iconsax.microphone : Iconsax.microphone_slash,
                  label: _micOn ? 'Mic On' : 'Mic Off',
                  active: _micOn,
                  onTap: () => setState(() => _micOn = !_micOn),
                ),
                const SizedBox(width: 24),
                _ControlToggle(
                  icon: _cameraOn ? Iconsax.video : Iconsax.video_slash,
                  label: _cameraOn ? 'Camera On' : 'Camera Off',
                  active: _cameraOn,
                  onTap: () => setState(() => _cameraOn = !_cameraOn),
                ),
              ],
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Join Call', onPressed: _enterWaitingRoom),
          ],
        ),
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppColors.white : AppColors.grey,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.white : AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ControlToggle extends StatelessWidget {
  const _ControlToggle({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: active
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.white,
            child: Icon(
              icon,
              color: active ? AppColors.primary : AppColors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}
