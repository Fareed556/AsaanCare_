import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../repositories/local_appointments_repository.dart';
import '../../data/dummy_doctors.dart';
import '../../data/dummy_promos.dart';
import '../../models/appointment.dart';
import '../../models/doctor.dart';
import '../../models/user_profile.dart';
import '../../routes/app_routes.dart';
import '../../screens/appointments/appointment_detail_screen.dart';
import '../../screens/notifications/notifications_screen.dart';
import '../../services/notification_store.dart';
import '../../services/user_profile_store.dart';
import '../../theme/app_colors.dart';
import '../../models/notification_model.dart';
import '../../utils/app_feedback.dart';
import '../../utils/app_icons.dart';
import '../../utils/date_time_format.dart';
import '../../utils/image_cache_hints.dart';
import '../../utils/page_transitions.dart';
import '../../utils/route_visibility.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/cards/appointment_card.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/doctor_avatar.dart';
import '../../widgets/common/fade_slide_switcher.dart';
import '../../widgets/common/scale_tap.dart';
import '../../widgets/common/shimmer_placeholder.dart';
import '../../widgets/doctors/doctor_list_card.dart';
import '../../widgets/home/promo_carousel.dart';

import '../../constants/patient_profile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.isTabVisible,
    required this.onProfileTap,
    required this.onHealthTap,
    required this.onAppointmentsTap,
  });

  final bool Function()? isTabVisible;
  final VoidCallback onProfileTap;
  final VoidCallback onHealthTap;
  final VoidCallback onAppointmentsTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _notificationStore = NotificationStore.instance;
  final _searchController = TextEditingController();
  final _searchQuery = ValueNotifier<String>('');
  final _appointmentsRepository = LocalAppointmentsRepository();

  Appointment? _upcomingAppointment;
  bool _loadingAppointment = true;

  @override
  void initState() {
    super.initState();
    _loadUpcomingAppointment();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        precacheImageSources(
          context,
          [
            ...DummyPromos.promos
                .take(2)
                .map((promo) => promo.imageAsset ?? promo.imageUrl)
                .whereType<String>(),
            ...DoctorsData.doctors.take(4).map((doctor) => doctor.imageUrl),
          ],
        ),
      );
    });
  }

  Future<void> _loadUpcomingAppointment() async {
    setState(() => _loadingAppointment = true);
    final appointments = await _appointmentsRepository.getAppointments();
    final upcoming = appointments
        .where(
          (a) =>
              a.status == AppointmentStatus.confirmed ||
              a.status == AppointmentStatus.pending,
        )
        .toList()
      ..sort(
        (a, b) => a.scheduledDateTime.compareTo(b.scheduledDateTime),
      );
    if (!mounted) return;
    setState(() {
      _upcomingAppointment = upcoming.isEmpty ? null : upcoming.first;
      _loadingAppointment = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchQuery.dispose();
    super.dispose();
  }

  List<Doctor> _searchDoctors(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return DoctorsData.doctors.where((doctor) {
      return doctor.name.toLowerCase().contains(q) ||
          doctor.specialty.toLowerCase().contains(q) ||
          doctor.hospitalName.toLowerCase().contains(q);
    }).toList();
  }

  void _openDoctorProfile(Doctor doctor) {
    Navigator.pushNamed(context, AppRoutes.doctorProfile, arguments: doctor);
  }

  Future<void> _openAppointmentDetail() async {
    final appointment = _upcomingAppointment;
    if (appointment == null) return;
    await Navigator.push(
      context,
      PageTransitions.sharedAxis(
        AppointmentDetailScreen(appointment: appointment),
        const RouteSettings(name: AppRoutes.appointmentDetail),
      ),
    );
    await _loadUpcomingAppointment();
  }

  void _openNotifications() {
    Navigator.push(
      context,
      PageTransitions.smooth(
        const NotificationsScreen(),
        const RouteSettings(name: AppRoutes.notifications),
      ),
    );
  }

  bool get _isTabVisible =>
      widget.isTabVisible?.call() ?? RouteVisibilityScope.of(context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _loadUpcomingAppointment,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StaggeredEntrance(
                  index: 0,
                  child: ValueListenableBuilder<UserProfile?>(
                    valueListenable: UserProfileStore.instance.profile,
                    builder: (context, profile, _) {
                      return _HomeHeader(
                        name: profile?.name ?? 'Patient',
                        avatarUrl:
                            profile?.avatarUrl ?? PatientProfile.avatarUrl,
                        notificationListenable:
                            _notificationStore.notifications,
                        onAvatarTap: widget.onProfileTap,
                        onNotificationTap: _openNotifications,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                StaggeredEntrance(
                  index: 1,
                  child: AppSearchBar(
                    controller: _searchController,
                    hintText: 'Search doctors, specialties, symptoms...',
                    showClearButton: true,
                    onDebouncedChanged: (value) => _searchQuery.value = value,
                  ),
                ),
                const SizedBox(height: 18),
                ValueListenableBuilder<String>(
                  valueListenable: _searchQuery,
                  builder: (context, query, _) {
                    final isSearching = query.trim().isNotEmpty;
                    return FadeSlideSwitcher(
                      child: isSearching
                          ? _SearchResults(
                              key: const ValueKey('search-results'),
                              results: _searchDoctors(query),
                              onDoctorTap: _openDoctorProfile,
                            )
                          : _NormalHomeContent(
                              key: const ValueKey('home-normal'),
                              loadingAppointment: _loadingAppointment,
                              upcomingAppointment: _upcomingAppointment,
                              isCarouselActive: _isTabVisible,
                              onDoctorsTap: () {
                                Navigator.pushNamed(
                                    context, AppRoutes.findDoctors);
                              },
                              onAppointmentTap: _openAppointmentDetail,
                              onHealthTap: widget.onHealthTap,
                              onAppointmentsTap: widget.onAppointmentsTap,
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.name,
    required this.avatarUrl,
    required this.notificationListenable,
    required this.onAvatarTap,
    required this.onNotificationTap,
  });

  final String name;
  final String avatarUrl;
  final ValueListenable<List<NotificationModel>> notificationListenable;
  final VoidCallback onAvatarTap;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ScaleTap(
          onTap: onAvatarTap,
          child: DoctorAvatar(
            imageUrl: avatarUrl,
            size: 52,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey),
              ),
              Text(
                '$name 👋',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.dark,
                ),
              ),
            ],
          ),
        ),
        ValueListenableBuilder<List<NotificationModel>>(
          valueListenable: notificationListenable,
          builder: (context, _, _) {
            final unreadCount = NotificationStore.instance.unreadCount;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: onNotificationTap,
                  tooltip: 'Notifications',
                  icon: const Icon(Iconsax.notification, color: AppColors.dark),
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 2),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      child: Text(
                        '$unreadCount',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good Morning,';
  if (hour < 17) return 'Good Afternoon,';
  return 'Good Evening,';
}

class _NormalHomeContent extends StatelessWidget {
  const _NormalHomeContent({
    super.key,
    required this.loadingAppointment,
    required this.upcomingAppointment,
    required this.isCarouselActive,
    required this.onDoctorsTap,
    required this.onAppointmentTap,
    required this.onHealthTap,
    required this.onAppointmentsTap,
  });

  final bool loadingAppointment;
  final Appointment? upcomingAppointment;
  final bool isCarouselActive;
  final VoidCallback onDoctorsTap;
  final VoidCallback onAppointmentTap;
  final VoidCallback onHealthTap;
  final VoidCallback onAppointmentsTap;

  @override
  Widget build(BuildContext context) {
    final dateLabel = upcomingAppointment != null
        ? formatDateWithDayLabel(upcomingAppointment!.scheduledDateTime)
        : 'No upcoming';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StaggeredEntrance(
          index: 2,
          child: PromoCarousel(isActive: isCarouselActive),
        ),
        const SizedBox(height: 22),
        StaggeredEntrance(
          index: 3,
          child: _SectionHeader(
            title: 'Quick Access',
            actionLabel: 'View All',
            onAction: () {
              showComingSoonSnackBar(context, feature: 'Quick access hub');
            },
          ),
        ),
        const SizedBox(height: 14),
        StaggeredEntrance(
          index: 4,
          child: _QuickAccessGrid(
            onDoctorsTap: onDoctorsTap,
            onHealthTap: onHealthTap,
            onAppointmentsTap: onAppointmentsTap,
          ),
        ),
        const SizedBox(height: 22),
        StaggeredEntrance(
          index: 5,
          child: _SectionHeader(
            title: 'Upcoming Appointment',
            actionLabel: dateLabel,
            onAction: null,
          ),
        ),
        const SizedBox(height: 12),
        if (loadingAppointment)
          const StaggeredEntrance(
            index: 6,
            child: ShimmerCard(height: 120),
          )
        else if (upcomingAppointment != null)
          StaggeredEntrance(
            index: 6,
            child: AppointmentCard(
              appointment: upcomingAppointment!,
              onTap: onAppointmentTap,
            ),
          )
        else
          StaggeredEntrance(
            index: 6,
            child: Text(
              'No upcoming appointments',
              style: GoogleFonts.poppins(color: AppColors.grey),
            ),
          ),
      ],
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    super.key,
    required this.results,
    required this.onDoctorTap,
  });

  final List<Doctor> results;
  final ValueChanged<Doctor> onDoctorTap;

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Center(
          child: Text(
            'No doctors found',
            style: GoogleFonts.poppins(color: AppColors.grey),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search Results',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: results.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final doctor = results[index];
            return DoctorListCard(
              doctor: doctor,
              onFavoriteToggle: () {
                DoctorsData.toggleFavorite(doctor.id);
              },
              onTap: () => onDoctorTap(doctor),
            );
          },
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.dark,
            ),
          ),
        ),
        if (onAction != null)
          ScaleTap(
            onTap: onAction!,
            child: Text(
              actionLabel,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          )
        else
          Text(
            actionLabel,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
      ],
    );
  }
}

class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid({
    required this.onDoctorsTap,
    required this.onHealthTap,
    required this.onAppointmentsTap,
  });

  final VoidCallback onDoctorsTap;
  final VoidCallback onHealthTap;
  final VoidCallback onAppointmentsTap;

  static const double _childAspectRatio = 0.78;

  @override
  Widget build(BuildContext context) {
    final items = <_QuickItem>[
      _QuickItem('Doctors', Iconsax.health, AppColors.primary, onDoctorsTap),
      _QuickItem('Appointments', Iconsax.calendar, AppColors.secondary,
          onAppointmentsTap),
      _QuickItem('Prescriptions', Iconsax.document_text, AppColors.pink, () {
        Navigator.pushNamed(context, AppRoutes.prescriptionsList);
      }),
      _QuickItem('Lab Tests', Iconsax.health, AppColors.purple, () {
        showComingSoonSnackBar(context, feature: 'Lab Tests');
      }),
      _QuickItem('Pharmacy', Iconsax.hospital, AppColors.warning, () {
        Navigator.pushNamed(context, AppRoutes.pharmacy);
      }),
      _QuickItem('Health Tools', Iconsax.heart, AppColors.amber, onHealthTap),
      _QuickItem('Records', Iconsax.folder_2, AppColors.green, () {
        Navigator.pushNamed(context, AppRoutes.medicalRecords);
      }),
      _QuickItem('More', Iconsax.element_3, AppColors.primary, () {
        showComingSoonSnackBar(context, feature: 'More services');
      }),
    ];

    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 14,
          crossAxisSpacing: 10,
          childAspectRatio: _childAspectRatio,
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          return ScaleTap(
            onTap: item.onTap,
            child: SizedBox.expand(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(item.icon, color: item.color, size: 22),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      item.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.dark,
                        height: 1.0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuickItem {
  const _QuickItem(this.label, this.icon, this.color, this.onTap);

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}
