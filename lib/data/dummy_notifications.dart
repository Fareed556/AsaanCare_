import '../models/notification_model.dart';

class DummyNotifications {
  DummyNotifications._();

  static List<NotificationModel> get initial => [
        NotificationModel(
          id: 'n1',
          title: 'Appointment Reminder',
          preview:
              'Your visit with Dr. Sarah Khan is tomorrow at 10:30 AM at Doctors Hospital.',
          body:
              'Hi,\n\nThis is a reminder that your cardiology appointment with Dr. Sarah Khan is scheduled for tomorrow at 10:30 AM at Doctors Hospital, Lahore.\n\nPlease arrive 15 minutes early and bring your previous reports.',
          type: NotificationType.appointment,
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          relatedId: 'apt-1',
        ),
        NotificationModel(
          id: 'n2',
          title: 'Lab Report Ready',
          preview:
              'Your blood test results from 10 May are now available in Medical Records.',
          body:
              'Your latest blood test report has been uploaded. You can view and download it from the Medical Records section of the app.',
          type: NotificationType.healthTip,
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        NotificationModel(
          id: 'n3',
          title: 'Free Health Checkup',
          preview:
              'Limited slots available this week — book your free checkup now.',
          body:
              'AsaanCare is offering free health checkup camps this week in Lahore and Karachi. Tap below to view participating hospitals and claim your slot.',
          type: NotificationType.promo,
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          relatedId: 'promo-checkup',
        ),
        NotificationModel(
          id: 'n4',
          title: 'Appointment Confirmed',
          preview:
              'Dr. Ayesha Malik confirmed your gynecology visit for 14 May.',
          body:
              'Your appointment with Dr. Ayesha Malik on 14 May at 2:00 PM has been confirmed. Consultation type: In-Person at Liaquat National Hospital.',
          type: NotificationType.appointment,
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
          relatedId: 'apt-2',
          isRead: true,
        ),
        NotificationModel(
          id: 'n5',
          title: 'Stay Hydrated',
          preview:
              'Health tip: Drink at least 8 glasses of water daily during summer.',
          body:
              'During hot weather, dehydration can worsen fatigue and headaches. Aim for 8–10 glasses of water per day and limit sugary drinks.',
          type: NotificationType.healthTip,
          timestamp: DateTime.now().subtract(const Duration(days: 3)),
          isRead: true,
        ),
        NotificationModel(
          id: 'n6',
          title: '24/7 Consultation Offer',
          preview:
              'Talk to a specialist anytime — first online consult at 20% off.',
          body:
              'Need medical advice late at night? Our 24/7 online consultation service connects you with verified doctors. Use code CARE24 for 20% off your first video visit.',
          type: NotificationType.promo,
          timestamp: DateTime.now().subtract(const Duration(days: 4)),
          relatedId: 'promo-247',
        ),
        NotificationModel(
          id: 'n7',
          title: 'Prescription Updated',
          preview:
              'Dr. Faisal Naseer added a new prescription to your records.',
          body:
              'A new dermatology prescription has been added to your medical records. Please review dosage instructions and set a reminder for your medication schedule.',
          type: NotificationType.healthTip,
          timestamp: DateTime.now().subtract(const Duration(days: 5)),
          isRead: true,
        ),
        NotificationModel(
          id: 'n8',
          title: 'Payment Received',
          preview: 'Rs. 1,500 consultation fee paid successfully.',
          body:
              'We received your payment of Rs. 1,500 for the consultation with Dr. Sarah Khan. A receipt has been added to your payment history.',
          type: NotificationType.promo,
          timestamp: DateTime.now().subtract(const Duration(days: 6)),
          isRead: true,
        ),
      ];
}
