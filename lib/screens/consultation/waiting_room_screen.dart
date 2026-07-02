import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../models/doctor_schedule.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/common/doctor_avatar.dart';
import 'call_screen.dart';

enum _WaitingPhase { waiting, connecting, doctorJoined }

class WaitingRoomScreen extends StatefulWidget {
  const WaitingRoomScreen({
    super.key,
    required this.session,
  });

  final ConsultationSessionArgs session;

  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  _WaitingPhase _phase = _WaitingPhase.waiting;
  Timer? _joinTimer;

  Doctor get _doctor => widget.session.appointment.doctor!;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _simulateDoctorJoin();
  }

  // TODO: BACKEND INTEGRATION — replace this simulated delay with real
  // socket/signaling listener that navigates to CallScreen only when
  // the doctor's app actually joins the session.
  void _simulateDoctorJoin() {
    _joinTimer = Timer(const Duration(seconds: 4), () async {
      if (!mounted) return;
      setState(() => _phase = _WaitingPhase.connecting);
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() => _phase = _WaitingPhase.doctorJoined);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      Navigator.push(
        context,
        PageTransitions.smooth(
          CallScreen(
            doctor: _doctor,
            isVideo: widget.session.isVideo,
            appointment: widget.session.appointment,
          ),
          const RouteSettings(name: AppRoutes.call),
        ),
      );
    });
  }

  @override
  void dispose() {
    _joinTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    final leave = await AppDialog.confirm(
      context,
      title: 'Leave waiting room?',
      message: 'You can rejoin when your appointment window opens.',
      confirmLabel: 'Leave',
      cancelLabel: 'Stay',
      isDestructive: true,
    );
    if (leave == true && mounted) {
      Navigator.popUntil(
        context,
        (route) => route.settings.name == AppRoutes.appointmentDetail,
      );
    }
  }

  String get _statusText {
    switch (_phase) {
      case _WaitingPhase.waiting:
        return 'Waiting for ${_doctor.name} to join...';
      case _WaitingPhase.connecting:
        return 'Connecting...';
      case _WaitingPhase.doctorJoined:
        return 'Doctor joined!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final appointment = widget.session.appointment;
    final typeLabel = widget.session.isVideo ? 'Video' : 'Audio';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Waiting Room',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          children: [
            const Spacer(),
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = 1.0 + (_pulseController.value * 0.08);
                  return Transform.scale(scale: scale, child: child);
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(
                        alpha: 0.25 + _pulseController.value * 0.35,
                      ),
                      width: 3,
                    ),
                  ),
                  child: DoctorAvatar(imageUrl: _doctor.imageUrl, size: 104),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _statusText,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '$typeLabel consultation',
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              WeeklyAvailability.formatDateLabel(appointment.scheduledDateTime),
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: _cancel,
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
