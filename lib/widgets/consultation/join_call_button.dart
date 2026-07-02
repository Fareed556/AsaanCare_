import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/appointment.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/appointment_join_utils.dart';
import '../../utils/page_transitions.dart';
import '../../screens/consultation/pre_call_screen.dart';

class JoinCallButton extends StatefulWidget {
  const JoinCallButton({
    super.key,
    required this.appointment,
    this.compact = false,
  });

  final Appointment appointment;
  final bool compact;

  @override
  State<JoinCallButton> createState() => _JoinCallButtonState();
}

class _JoinCallButtonState extends State<JoinCallButton>
    with SingleTickerProviderStateMixin {
  bool _debugBypass = false;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  JoinCallAvailability get _availability {
    return AppointmentJoinUtils.joinAvailability(
      widget.appointment,
      debugBypass: _debugBypass,
    );
  }

  void _join() {
    final doctor = widget.appointment.doctor;
    if (doctor == null) return;
    final isVideo =
        widget.appointment.consultationType ==
        AppointmentConsultationType.video;
    final session = ConsultationSessionArgs(
      appointment: widget.appointment,
      isVideo: isVideo,
    );
    Navigator.push(
      context,
      PageTransitions.smooth(
        PreCallScreen(session: session),
        const RouteSettings(name: AppRoutes.preCall),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.appointment.isTelemedicine) {
      return const SizedBox.shrink();
    }

    final availability = _availability;
    final canJoin = availability == JoinCallAvailability.open;
    final isMissed = availability == JoinCallAvailability.missed;
    final label = AppointmentJoinUtils.joinButtonLabel(availability);

    Widget button = SizedBox(
      width: widget.compact ? null : double.infinity,
      height: widget.compact ? 40 : 48,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: canJoin
              ? AppColors.primary
              : AppColors.grey.withValues(alpha: 0.25),
          foregroundColor: canJoin ? AppColors.white : AppColors.grey,
          elevation: canJoin ? 4 : 0,
          shadowColor: canJoin
              ? AppColors.primary.withValues(alpha: 0.45)
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: canJoin ? _join : null,
        icon: Icon(
          isMissed ? Iconsax.close_circle : Iconsax.video,
          size: 18,
        ),
        label: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: widget.compact ? 12 : 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );

    if (canJoin) {
      button = AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 + (_pulseController.value * 0.02),
            child: child,
          );
        },
        child: button,
      );
    }

    return GestureDetector(
      // DEBUG ONLY — remove or guard properly before production.
      onLongPress: kDebugMode
          ? () {
              setState(() => _debugBypass = true);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Debug: Join enabled',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          : null,
      child: button,
    );
  }
}
