import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/dummy_appointments.dart';
import '../../models/appointment.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/cards/appointment_card.dart';
import 'appointment_detail_screen.dart';

class MyAppointmentsScreen extends StatefulWidget {
  const MyAppointmentsScreen({super.key});

  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openDetail(Appointment appointment) {
    Navigator.push(
      context,
      PageTransitions.sharedAxis(
        AppointmentDetailScreen(appointment: appointment),
        const RouteSettings(name: AppRoutes.appointmentDetail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Text(
                'My Appointments',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.dark,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              indicatorColor: AppColors.primary,
              labelStyle: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: GoogleFonts.poppins(fontSize: 13),
              tabs: const [
                Tab(text: 'Upcoming'),
                Tab(text: 'Completed'),
                Tab(text: 'Cancelled'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _AppointmentList(
                    appointments: AppointmentsData.upcomingList(),
                    emptyLabel: 'No upcoming appointments',
                    onTap: _openDetail,
                  ),
                  _AppointmentList(
                    appointments: AppointmentsData.completedList(),
                    emptyLabel: 'No completed appointments',
                    onTap: _openDetail,
                  ),
                  _AppointmentList(
                    appointments: AppointmentsData.cancelledList(),
                    emptyLabel: 'No cancelled appointments',
                    onTap: _openDetail,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentList extends StatelessWidget {
  const _AppointmentList({
    required this.appointments,
    required this.emptyLabel,
    required this.onTap,
  });

  final List<Appointment> appointments;
  final String emptyLabel;
  final ValueChanged<Appointment> onTap;

  @override
  Widget build(BuildContext context) {
    if (appointments.isEmpty) {
      return Center(
        child: Text(
          emptyLabel,
          style: GoogleFonts.poppins(color: AppColors.grey),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: appointments.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final appointment = appointments[index];
        return StaggeredEntrance(
          index: index,
          child: AppointmentCard(
            appointment: appointment,
            onTap: () => onTap(appointment),
          ),
        );
      },
    );
  }
}
