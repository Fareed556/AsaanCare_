import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../repositories/appointments_repository.dart';
import '../../repositories/local_appointments_repository.dart';
import '../../theme/app_colors.dart';
import '../../utils/consultation_navigation.dart';
import '../../widgets/auth_success_overlay.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/doctor_avatar.dart';

class CallSummaryScreen extends StatefulWidget {
  CallSummaryScreen({
    super.key,
    required this.appointment,
    required this.callDuration,
    AppointmentsRepository? repository,
  }) : repository = repository ?? LocalAppointmentsRepository();

  final Appointment appointment;
  final String callDuration;
  final AppointmentsRepository repository;

  @override
  State<CallSummaryScreen> createState() => _CallSummaryScreenState();
}

class _CallSummaryScreenState extends State<CallSummaryScreen> {
  int _rating = 0;
  final _feedbackController = TextEditingController();

  Doctor? get _doctor => widget.appointment.doctor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AuthSuccessOverlay.run(
        context: context,
        task: () => Future<void>.delayed(const Duration(milliseconds: 700)),
        onComplete: () {},
      );
    });
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool skipped}) async {
    final updated = widget.appointment.copyWith(
      status: AppointmentStatus.completed,
    );
    await widget.repository.updateAppointment(updated);

    if (!mounted) return;
    ConsultationNavigation.exitToHome(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          skipped
              ? 'Consultation completed'
              : 'Thank you for your feedback!',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = _doctor;
    if (doctor == null) {
      return const Scaffold(
        body: Center(child: Text('Doctor not found')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Consultation Complete',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => _submit(skipped: true),
            child: Text(
              'Skip',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColors.grey,
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          children: [
            DoctorAvatar(imageUrl: doctor.imageUrl, size: 72),
            const SizedBox(height: 12),
            Text(
              doctor.name,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Call duration: ${widget.callDuration}',
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.grey),
            ),
            const SizedBox(height: 28),
            Text(
              'How was your consultation?',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final star = index + 1;
                final filled = star <= _rating;
                return IconButton(
                  onPressed: () => setState(() => _rating = star),
                  icon: Icon(
                    filled ? Iconsax.star1 : Iconsax.star,
                    color: filled ? AppColors.amber : AppColors.lightBlue,
                    size: 32,
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _feedbackController,
              maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Optional feedback...',
                hintStyle: GoogleFonts.poppins(color: AppColors.grey),
                filled: true,
                fillColor: AppColors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.lightBlue),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.lightBlue),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const Spacer(),
            PrimaryButton(
              label: 'Submit & Done',
              onPressed:
                  _rating > 0 ? () => _submit(skipped: false) : null,
            ),
          ],
        ),
      ),
    );
  }
}
