import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../data/dummy_doctors.dart';
import '../../models/consultation_option.dart';
import '../../models/doctor.dart';
import '../../models/doctor_schedule.dart';
import '../../repositories/local_chat_repository.dart';
import '../../repositories/local_schedule_repository.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/doctor_hero_image.dart';
import '../../widgets/doctors/schedule_calendar.dart';
import '../../widgets/profile_stats_row.dart';
import '../consultation/chat_screen.dart';
import 'hospital_map_screen.dart';

const double _horizontalMargin = 16;
const double _sectionGap = 16;
const double _photoHeight = 300;

class DoctorProfileScreen extends StatefulWidget {
  const DoctorProfileScreen({super.key, required this.doctor});

  final Doctor doctor;

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  bool _aboutExpanded = false;
  ConsultationOption? _selectedOption;
  TimeOfDay? _selectedSlot;
  WeeklyAvailability? _availability;
  bool _loadingSchedule = true;
  final _scheduleRepository = LocalScheduleRepository();

  Doctor get _doctor {
    return DoctorsData.findById(widget.doctor.id) ?? widget.doctor;
  }

  @override
  void initState() {
    super.initState();
    final options = _doctor.consultationOptions;
    if (options.isNotEmpty) {
      _selectedOption = options.first;
    }
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    final schedule =
        await _scheduleRepository.getSchedule(widget.doctor.id);
    if (!mounted) return;
    final today = DateTime.now();
    final slots = schedule.generateBookableSlotsForDate(today);
    TimeOfDay? firstSlot;
    for (final slot in slots) {
      if (!schedule.isSlotBooked(today, slot)) {
        firstSlot = slot;
        break;
      }
    }
    setState(() {
      _availability = schedule;
      _loadingSchedule = false;
      _selectedSlot = firstSlot;
    });
  }

  List<TimeOfDay> get _todaySlots {
    if (_availability == null) return [];
    return _availability!.generateBookableSlotsForDate(DateTime.now());
  }

  void _toggleFavorite() {
    DoctorsData.toggleFavorite(_doctor.id);
    setState(() {});
  }

  String get _todayLabel {
    return WeeklyAvailability.formatDateLabel(DateTime.now());
  }

  void _bookAppointment() {
    final option = _selectedOption;
    if (option == null) return;

    switch (option.type) {
      case ConsultationOptionType.clinic:
        Navigator.pushNamed(
          context,
          AppRoutes.bookAppointment,
          arguments: _doctor,
        );
      case ConsultationOptionType.video:
        Navigator.pushNamed(
          context,
          AppRoutes.bookAppointment,
          arguments: _doctor,
        );
      case ConsultationOptionType.chat:
        Navigator.push(
          context,
          PageTransitions.smooth(
            ChatScreen(
              doctor: _doctor,
              repository: LocalChatRepository(),
            ),
            const RouteSettings(name: AppRoutes.chat),
          ),
        );
    }
  }

  void _openMap() {
    Navigator.push(
      context,
      PageTransitions.smooth(
        HospitalMapScreen(doctor: _doctor),
        const RouteSettings(name: AppRoutes.hospitalMap),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = _doctor;
    final aboutNeedsExpand = doctor.about.length > 100;
    final aboutText = (!_aboutExpanded && aboutNeedsExpand)
        ? '${doctor.about.substring(0, 100).trim()}...'
        : doctor.about;
    final today = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DoctorPhotoHeader(
                    doctor: doctor,
                    onBack: () => Navigator.pop(context),
                    onFavorite: _toggleFavorite,
                    onShare: () {
                      AppSnackBar.show(context, message: 'Share coming soon');
                    },
                  ),
                  Transform.translate(
                    offset: const Offset(0, -14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _horizontalMargin,
                      ),
                      child: _DoctorInfoCard(doctor: doctor),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _horizontalMargin,
                      6,
                      _horizontalMargin,
                      16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProfileSectionCard(
                          child: ProfileStatsRow(
                            recommendationPercent:
                                doctor.recommendationPercent,
                            rating: doctor.rating,
                            reviewCount: doctor.reviewCount,
                            patientCount: doctor.patientCount,
                          ),
                        ),
                        const SizedBox(height: _sectionGap),
                        _ProfileSectionCard(
                          title: 'About',
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                height: 1.55,
                                color: AppColors.grey,
                              ),
                              children: [
                                TextSpan(text: aboutText),
                                if (aboutNeedsExpand)
                                  WidgetSpan(
                                    alignment:
                                        PlaceholderAlignment.baseline,
                                    baseline: TextBaseline.alphabetic,
                                    child: GestureDetector(
                                      onTap: () => setState(
                                        () => _aboutExpanded =
                                            !_aboutExpanded,
                                      ),
                                      child: Text(
                                        _aboutExpanded
                                            ? ' Less'
                                            : ' Read More',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: _sectionGap),
                        _ProfileSectionCard(
                          title: 'Hospital',
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor.hospitalName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.dark,
                                      ),
                                    ),
                                    if (doctor.formattedDistance != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        doctor.formattedDistance!,
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: AppColors.grey,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              OutlinedButton(
                                onPressed: _openMap,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(
                                    color: AppColors.primary,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'View on Map',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Iconsax.arrow_right_3,
                                      size: 14,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: _sectionGap),
                        _ProfileSectionCard(
                          title: 'Consultation Options',
                          child: SizedBox(
                            height: 148,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: doctor.consultationOptions.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (context, index) {
                                final option =
                                    doctor.consultationOptions[index];
                                return _ConsultationOptionCard(
                                  option: option,
                                  selected: _selectedOption == option,
                                  onTap: () => setState(
                                    () => _selectedOption = option,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: _sectionGap),
                        if (_availability != null)
                          _ProfileSectionCard(
                            title: 'Weekly Hours',
                            child: WeeklyScheduleSummary(
                              availability: _availability!,
                            ),
                          ),
                        if (_availability != null)
                          const SizedBox(height: _sectionGap),
                        _ProfileSectionCard(
                          title: 'Available Slots',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _todayLabel,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (_loadingSchedule)
                                const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(12),
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              else if (_availability == null)
                                const SizedBox.shrink()
                              else
                                ScheduleTimeSlotGrid(
                                  slots: _todaySlots,
                                  selectedTime: _selectedSlot,
                                  selectedDate: today,
                                  availability: _availability!,
                                  doctorName: doctor.name,
                                  onTimeSelected: (time) =>
                                      setState(() => _selectedSlot = time),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              _horizontalMargin,
              0,
              _horizontalMargin,
              16,
            ),
            child: PrimaryButton(
              label: 'Book Appointment',
              onPressed: _bookAppointment,
            ),
          ),
        ],
      ),
    );
  }
}

/// Zone A — hero photo with floating controls.
class _DoctorPhotoHeader extends StatelessWidget {
  const _DoctorPhotoHeader({
    required this.doctor,
    required this.onBack,
    required this.onFavorite,
    required this.onShare,
  });

  final Doctor doctor;
  final VoidCallback onBack;
  final VoidCallback onFavorite;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return SizedBox(
      height: _photoHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: 'doctor-${doctor.id}',
            child: DoctorHeroImage(
              imageUrl: doctor.imageUrl,
              height: _photoHeight,
              borderRadius: BorderRadius.zero,
            ),
          ),
          Positioned(
            top: topPadding + 8,
            left: 12,
            child: _FloatingControl(
              icon: Icons.arrow_back_ios_new_rounded,
              iconSize: 18,
              onTap: onBack,
            ),
          ),
          Positioned(
            top: topPadding + 8,
            right: 12,
            child: Row(
              children: [
                _FloatingControl(
                  icon: Iconsax.share,
                  onTap: onShare,
                ),
                const SizedBox(width: 8),
                _FloatingControl(
                  icon: doctor.isFavorite ? Iconsax.heart5 : Iconsax.heart,
                  iconColor:
                      doctor.isFavorite ? AppColors.danger : AppColors.white,
                  onTap: onFavorite,
                ),
              ],
            ),
          ),
          if (doctor.isTopRated)
            const Positioned(
              bottom: 12,
              right: 12,
              child: _CornerTopRatedTag(),
            ),
        ],
      ),
    );
  }
}

class _FloatingControl extends StatelessWidget {
  const _FloatingControl({
    required this.icon,
    required this.onTap,
    this.iconSize = 20,
    this.iconColor = AppColors.white,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double iconSize;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.dark.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: iconSize, color: iconColor),
        ),
      ),
    );
  }
}

class _CornerTopRatedTag extends StatelessWidget {
  const _CornerTopRatedTag();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.amber, AppColors.amberDark],
        ),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: AppColors.amber.withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Iconsax.star1,
              size: 11,
              color: AppColors.white.withValues(alpha: 0.95),
            ),
            const SizedBox(width: 4),
            Text(
              'Top Rated',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Zone B — all doctor text and verification badges.
class _DoctorInfoCard extends StatelessWidget {
  const _DoctorInfoCard({required this.doctor});

  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final credentials =
        '${doctor.qualification} • PMDC # ${doctor.pmdcNumber} • ${doctor.yearsExperience}+ Years Exp.';

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  doctor.name,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dark,
                    height: 1.2,
                  ),
                ),
              ),
              if (doctor.isVerifiedDoctor || doctor.isPmdcVerified) ...[
                const SizedBox(width: 8),
                const Icon(
                  Iconsax.verify5,
                  size: 22,
                  color: AppColors.primary,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  doctor.specialty,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.grey,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: doctor.availability == DoctorAvailability.busy
                      ? const Color(0xFFFFEBEE)
                      : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: doctor.availability == DoctorAvailability.busy
                            ? AppColors.danger
                            : AppColors.green,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      doctor.availability == DoctorAvailability.busy
                          ? 'Busy'
                          : 'Online',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: doctor.availability == DoctorAvailability.busy
                            ? AppColors.danger
                            : AppColors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            credentials,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.45,
              color: AppColors.dark.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.lightBlue),
          const SizedBox(height: 16),
          _VerificationChips(doctor: doctor),
        ],
      ),
    );
  }
}

class _ProfileSectionCard extends StatelessWidget {
  const _ProfileSectionCard({
    required this.child,
    this.title,
  });

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.lightBlue),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

class _VerificationChips extends StatelessWidget {
  const _VerificationChips({required this.doctor});

  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];

    if (doctor.isVerifiedDoctor) {
      chips.add(_chip('Verified Doctor', Iconsax.verify));
    }
    if (doctor.isPmdcVerified) {
      chips.add(_chip('PMDC Verified', Iconsax.verify));
    }
    chips.add(_chip('${doctor.formattedPatientCount} Patients', Iconsax.people));

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips,
    );
  }

  Widget _chip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lightBlue),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.green),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.dark,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsultationOptionCard extends StatelessWidget {
  const _ConsultationOptionCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final ConsultationOption option;
  final bool selected;
  final VoidCallback onTap;

  Color get _accent {
    switch (option.type) {
      case ConsultationOptionType.video:
        return AppColors.primary;
      case ConsultationOptionType.clinic:
        return AppColors.danger;
      case ConsultationOptionType.chat:
        return AppColors.purple;
    }
  }

  IconData get _icon {
    switch (option.type) {
      case ConsultationOptionType.video:
        return Iconsax.video;
      case ConsultationOptionType.clinic:
        return Iconsax.hospital;
      case ConsultationOptionType.chat:
        return Iconsax.message;
    }
  }

  IconData get _footerIcon {
    switch (option.type) {
      case ConsultationOptionType.video:
        return Iconsax.clock;
      case ConsultationOptionType.clinic:
        return Iconsax.building;
      case ConsultationOptionType.chat:
        return Iconsax.message_text;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 130,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? _accent : AppColors.lightBlue,
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.dark.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_icon, size: 20, color: _accent),
                const Spacer(),
                if (selected)
                  Icon(Iconsax.tick_circle5, size: 18, color: _accent),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              option.label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Rs. ${option.price.toInt()}',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Icon(_footerIcon, size: 12, color: AppColors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    option.durationLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
