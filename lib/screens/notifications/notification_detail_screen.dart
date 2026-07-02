import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/dummy_appointments.dart';
import '../../models/notification_model.dart';
import '../../routes/app_routes.dart';
import '../../services/notification_store.dart';
import '../../theme/app_colors.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/buttons/primary_button.dart';
import '../appointments/appointment_detail_screen.dart';

class NotificationDetailScreen extends StatefulWidget {
  const NotificationDetailScreen({super.key, required this.notificationId});

  final String notificationId;

  @override
  State<NotificationDetailScreen> createState() =>
      _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends State<NotificationDetailScreen> {
  final _store = NotificationStore.instance;

  @override
  void initState() {
    super.initState();
    _store.markAsRead(widget.notificationId);
  }

  NotificationModel? get _notification => _store.findById(widget.notificationId);

  String get _screenTitle {
    switch (_notification?.type) {
      case NotificationType.appointment:
        return 'Appointment Reminder';
      case NotificationType.promo:
        return 'Promo Alert';
      case NotificationType.healthTip:
        return 'Health Tip';
      case null:
        return 'Notification';
    }
  }

  void _handleAction() {
    final notification = _notification;
    if (notification == null) return;

    switch (notification.type) {
      case NotificationType.appointment:
        final appointment = AppointmentsData.findById(
          notification.relatedId ?? 'apt-1',
        );
        if (appointment == null) return;
        Navigator.push(
          context,
          PageTransitions.smooth(
            AppointmentDetailScreen(appointment: appointment),
            const RouteSettings(name: AppRoutes.appointmentDetail),
          ),
        );
      case NotificationType.promo:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'View offer coming soon',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      case NotificationType.healthTip:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Read more coming soon',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    }
  }

  String get _actionLabel {
    switch (_notification?.type) {
      case NotificationType.appointment:
        return 'View Appointment';
      case NotificationType.promo:
        return 'View Offer';
      case NotificationType.healthTip:
        return 'Read More';
      case null:
        return 'OK';
    }
  }

  @override
  Widget build(BuildContext context) {
    final notification = _notification;
    if (notification == null) {
      return Scaffold(
        body: Center(
          child: Text(
            'Notification not found',
            style: GoogleFonts.poppins(color: AppColors.grey),
          ),
        ),
      );
    }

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
        centerTitle: true,
        title: Text(
          _screenTitle,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatTimestamp(notification.timestamp),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    notification.body,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      height: 1.6,
                      color: AppColors.dark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: PrimaryButton(
              label: _actionLabel,
              onPressed: _handleAction,
            ),
          ),
        ],
      ),
    );
  }

  static String _formatTimestamp(DateTime timestamp) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = timestamp.hour > 12 ? timestamp.hour - 12 : timestamp.hour;
    final period = timestamp.hour >= 12 ? 'PM' : 'AM';
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final displayHour = hour == 0 ? 12 : hour;
    return '${timestamp.day} ${months[timestamp.month - 1]} ${timestamp.year} · $displayHour:$minute $period';
  }
}
