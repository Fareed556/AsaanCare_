// TODO: BACKEND INTEGRATION — replace placeholder video views with real
// WebRTC/Agora/Twilio video streams when backend signaling server is ready.
// UI/UX flow is complete and shouldn't need restructuring, just swap the
// video render widgets.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/common/doctor_hero_image.dart';
import 'call_summary_screen.dart';

class CallScreen extends StatefulWidget {
  const CallScreen({
    super.key,
    required this.doctor,
    required this.isVideo,
    required this.appointment,
  });

  final Doctor doctor;
  final bool isVideo;
  final Appointment appointment;

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  String _durationText = '00:00';
  bool _muted = false;
  bool _cameraOn = true;
  bool _speakerOn = true;

  @override
  void initState() {
    super.initState();
    _stopwatch.start();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _tick() {
    final elapsed = _stopwatch.elapsed;
    final minutes = elapsed.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = elapsed.inSeconds.remainder(60).toString().padLeft(2, '0');
    setState(() => _durationText = '$minutes:$seconds');
  }

  Future<void> _endCall() async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'End Call?',
      message: 'Are you sure you want to end this consultation?',
      confirmLabel: 'End Call',
      cancelLabel: 'Cancel',
      isDestructive: true,
    );

    if (confirmed != true || !mounted) return;

    final duration = _durationText;
    Navigator.push(
      context,
      PageTransitions.smooth(
        CallSummaryScreen(
          appointment: widget.appointment,
          callDuration: duration,
        ),
        const RouteSettings(name: AppRoutes.callSummary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = widget.doctor;

    return Scaffold(
      backgroundColor: AppColors.dark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          DoctorHeroImage(
            imageUrl: doctor.imageUrl,
            height: double.infinity,
            borderRadius: BorderRadius.zero,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.dark.withValues(alpha: 0.35),
                  AppColors.dark.withValues(alpha: 0.75),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                Text(
                  doctor.name,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.isVideo ? 'Video Consultation' : 'Audio Consultation',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _durationText,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                const Spacer(),
                if (widget.isVideo)
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16, top: 8),
                      child: Container(
                        width: 100,
                        height: 140,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A3555),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Iconsax.user,
                              color: AppColors.white,
                              size: 28,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'You',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _CallControl(
                        icon: _muted
                            ? Iconsax.microphone_slash
                            : Iconsax.microphone,
                        label: _muted ? 'Unmute' : 'Mute',
                        onTap: () => setState(() => _muted = !_muted),
                      ),
                      if (widget.isVideo)
                        _CallControl(
                          icon: _cameraOn
                              ? Iconsax.video
                              : Iconsax.video_slash,
                          label: _cameraOn ? 'Cam Off' : 'Cam On',
                          onTap: () => setState(() => _cameraOn = !_cameraOn),
                        ),
                      _CallControl(
                        icon: _speakerOn
                            ? Iconsax.volume_high
                            : Iconsax.volume_slash,
                        label: 'Speaker',
                        onTap: () => setState(() => _speakerOn = !_speakerOn),
                      ),
                      _CallControl(
                        icon: Iconsax.call_slash,
                        label: 'End',
                        isDestructive: true,
                        onTap: _endCall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CallControl extends StatelessWidget {
  const _CallControl({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final bg = isDestructive
        ? Colors.redAccent
        : AppColors.white.withValues(alpha: 0.18);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: bg,
            child: Icon(icon, color: AppColors.white, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
