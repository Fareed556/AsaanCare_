import 'package:flutter/material.dart';
import 'package:asaancare/models/appointment.dart';
import 'package:asaancare/models/doctor.dart';
import 'package:asaancare/models/medicine.dart';
import 'package:asaancare/models/pharmacy_order.dart';
import 'package:asaancare/models/prescription.dart';
import 'package:asaancare/screens/consultation/call_screen.dart';
import 'package:asaancare/screens/consultation/call_summary_screen.dart';
import 'package:asaancare/screens/consultation/chat_screen.dart';
import 'package:asaancare/screens/consultation/pre_call_screen.dart';
import 'package:asaancare/screens/consultation/waiting_room_screen.dart';
import 'package:asaancare/screens/auth/forgot_password_screen.dart';
import 'package:asaancare/screens/auth/login_screen.dart';
import 'package:asaancare/screens/auth/otp_verify_screen.dart';
import 'package:asaancare/screens/auth/reset_password_screen.dart';
import 'package:asaancare/screens/auth/signup_screen.dart';
import 'package:asaancare/screens/doctors/book_appointment_screen.dart';
import 'package:asaancare/screens/doctors/doctor_profile_screen.dart';
import 'package:asaancare/screens/doctors/find_doctors_screen.dart';
import 'package:asaancare/screens/doctors/hospital_map_screen.dart';
import 'package:asaancare/screens/main_shell.dart';
import 'package:asaancare/screens/onboarding/onboarding_screen.dart';
import 'package:asaancare/screens/pharmacy/cart_screen.dart';
import 'package:asaancare/screens/pharmacy/checkout_screen.dart';
import 'package:asaancare/screens/pharmacy/medicine_detail_screen.dart';
import 'package:asaancare/screens/pharmacy/order_tracking_screen.dart';
import 'package:asaancare/screens/pharmacy/pharmacy_screen.dart';
import 'package:asaancare/screens/prescriptions/prescription_detail_screen.dart';
import 'package:asaancare/screens/prescriptions/prescriptions_list_screen.dart';
import 'package:asaancare/screens/appointments/appointment_detail_screen.dart';
import 'package:asaancare/repositories/local_cart_repository.dart';
import 'package:asaancare/repositories/local_chat_repository.dart';
import 'package:asaancare/repositories/local_medicines_repository.dart';
import 'package:asaancare/repositories/local_pharmacy_orders_repository.dart';
import 'package:asaancare/repositories/local_records_repository.dart';
import 'package:asaancare/repositories/local_wallet_repository.dart';
import 'package:asaancare/screens/records/medical_records_screen.dart';
import 'package:asaancare/screens/notifications/notifications_screen.dart';
import 'package:asaancare/screens/notifications/notification_detail_screen.dart';
import 'package:asaancare/services/auth_service.dart';
import 'package:asaancare/utils/page_transitions.dart';

class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String otpVerify = '/otp-verify';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String findDoctors = '/find-doctors';
  static const String doctorProfile = '/doctor-profile';
  static const String bookAppointment = '/book-appointment';
  static const String medicalRecords = '/medical-records';
  static const String appointmentDetail = '/appointment-detail';
  static const String notifications = '/notifications';
  static const String notificationDetail = '/notification-detail';
  static const String hospitalMap = '/hospital-map';
  static const String preCall = '/pre-call';
  static const String waitingRoom = '/waiting-room';
  static const String call = '/call';
  static const String callSummary = '/call-summary';
  static const String chat = '/chat';
  static const String pharmacy = '/pharmacy';
  static const String medicineDetail = '/medicine-detail';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderTracking = '/order-tracking';
  static const String prescriptionsList = '/prescriptions';
  static const String prescriptionDetail = '/prescription-detail';

  static LocalMedicinesRepository? _pharmacyMedicines;
  static LocalCartRepository? _pharmacyCart;
  static LocalPharmacyOrdersRepository? _pharmacyOrders;
  static LocalWalletRepository? _pharmacyWallet;

  static ({
    LocalMedicinesRepository medicines,
    LocalCartRepository cart,
    LocalPharmacyOrdersRepository orders,
    LocalWalletRepository wallet,
  }) _pharmacyDeps() {
    _pharmacyMedicines ??= LocalMedicinesRepository();
    _pharmacyCart ??=
        LocalCartRepository(medicinesRepository: _pharmacyMedicines!);
    _pharmacyOrders ??=
        LocalPharmacyOrdersRepository(medicinesRepository: _pharmacyMedicines!);
    _pharmacyWallet ??= LocalWalletRepository();
    return (
      medicines: _pharmacyMedicines!,
      cart: _pharmacyCart!,
      orders: _pharmacyOrders!,
      wallet: _pharmacyWallet!,
    );
  }

  static Route<dynamic> smoothRoute(Widget page, RouteSettings settings) {
    return PageTransitions.smooth(page, settings);
  }

  static Route<dynamic> _routeError(RouteSettings settings) {
    return smoothRoute(_RouteErrorScreen(routeName: settings.name), settings);
  }

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return smoothRoute(const OnboardingScreen(), settings);
      case login:
        return smoothRoute(const LoginScreen(), settings);
      case signup:
        return smoothRoute(const SignupScreen(), settings);
      case forgotPassword:
        return smoothRoute(const ForgotPasswordScreen(), settings);
      case resetPassword:
        return smoothRoute(const ResetPasswordScreen(), settings);
      case home:
        return smoothRoute(const MainShell(), settings);
      case findDoctors:
        return smoothRoute(const FindDoctorsScreen(), settings);
      case doctorProfile:
        final args = settings.arguments;
        if (args is Doctor) {
          return smoothRoute(DoctorProfileScreen(doctor: args), settings);
        }
        return _routeError(settings);
      case bookAppointment:
        final bookArgs = settings.arguments;
        if (bookArgs is Doctor) {
          return smoothRoute(
            BookAppointmentScreen(doctor: bookArgs),
            settings,
          );
        }
        return _routeError(settings);
      case medicalRecords:
        return smoothRoute(
          MedicalRecordsScreen(repository: LocalRecordsRepository()),
          settings,
        );
      case appointmentDetail:
        final appointmentArgs = settings.arguments;
        if (appointmentArgs is Appointment) {
          return smoothRoute(
            AppointmentDetailScreen(appointment: appointmentArgs),
            settings,
          );
        }
        return _routeError(settings);
      case notifications:
        return smoothRoute(const NotificationsScreen(), settings);
      case notificationDetail:
        final notificationId = settings.arguments;
        if (notificationId is String) {
          return smoothRoute(
            NotificationDetailScreen(notificationId: notificationId),
            settings,
          );
        }
        return _routeError(settings);
      case hospitalMap:
        final mapArgs = settings.arguments;
        if (mapArgs is Doctor) {
          return smoothRoute(HospitalMapScreen(doctor: mapArgs), settings);
        }
        return _routeError(settings);
      case preCall:
        final preCallArgs = settings.arguments;
        if (preCallArgs is ConsultationSessionArgs) {
          return smoothRoute(PreCallScreen(session: preCallArgs), settings);
        }
        return _routeError(settings);
      case waitingRoom:
        final waitingArgs = settings.arguments;
        if (waitingArgs is ConsultationSessionArgs) {
          return smoothRoute(
            WaitingRoomScreen(session: waitingArgs),
            settings,
          );
        }
        return _routeError(settings);
      case call:
        final callArgs = settings.arguments;
        if (callArgs is ConsultationSessionArgs) {
          final doctor = callArgs.appointment.doctor;
          if (doctor == null) return _routeError(settings);
          return smoothRoute(
            CallScreen(
              doctor: doctor,
              isVideo: callArgs.isVideo,
              appointment: callArgs.appointment,
            ),
            settings,
          );
        }
        return _routeError(settings);
      case callSummary:
        final summaryArgs = settings.arguments;
        if (summaryArgs is Map<String, dynamic>) {
          final appointment = summaryArgs['appointment'];
          final duration = summaryArgs['duration'];
          if (appointment is Appointment && duration is String) {
            return smoothRoute(
              CallSummaryScreen(
                appointment: appointment,
                callDuration: duration,
              ),
              settings,
            );
          }
        }
        return _routeError(settings);
      case chat:
        final chatArgs = settings.arguments;
        if (chatArgs is Doctor) {
          return smoothRoute(
            ChatScreen(
              doctor: chatArgs,
              repository: LocalChatRepository(),
            ),
            settings,
          );
        }
        return _routeError(settings);
      case otpVerify:
        final args = settings.arguments;
        if (args is OtpVerifyArgs) {
          return smoothRoute(
            OtpVerifyScreen(
              phone: args.phone,
              email: args.email,
              purpose: args.purpose,
            ),
            settings,
          );
        }
        return _routeError(settings);
      case pharmacy:
        final deps = _pharmacyDeps();
        return smoothRoute(
          PharmacyScreen(
            medicinesRepository: deps.medicines,
            cartRepository: deps.cart,
          ),
          settings,
        );
      case medicineDetail:
        final medicineArgs = settings.arguments;
        if (medicineArgs is Medicine) {
          final deps = _pharmacyDeps();
          return smoothRoute(
            MedicineDetailScreen(
              medicine: medicineArgs,
              cartRepository: deps.cart,
            ),
            settings,
          );
        }
        return _routeError(settings);
      case cart:
        final deps = _pharmacyDeps();
        return smoothRoute(
          CartScreen(
            medicinesRepository: deps.medicines,
            cartRepository: deps.cart,
          ),
          settings,
        );
      case checkout:
        final deps = _pharmacyDeps();
        return smoothRoute(
          CheckoutScreen(
            cartRepository: deps.cart,
            walletRepository: deps.wallet,
            ordersRepository: deps.orders,
          ),
          settings,
        );
      case orderTracking:
        final trackingArgs = settings.arguments;
        if (trackingArgs is PharmacyOrder) {
          final deps = _pharmacyDeps();
          return smoothRoute(
            OrderTrackingScreen(
              order: trackingArgs,
              ordersRepository: deps.orders,
            ),
            settings,
          );
        }
        return _routeError(settings);
      case prescriptionsList:
        return smoothRoute(PrescriptionsListScreen(), settings);
      case prescriptionDetail:
        final prescriptionArgs = settings.arguments;
        if (prescriptionArgs is Prescription) {
          final deps = _pharmacyDeps();
          return smoothRoute(
            PrescriptionDetailScreen(
              prescription: prescriptionArgs,
              medicinesRepository: deps.medicines,
              cartRepository: deps.cart,
            ),
            settings,
          );
        }
        return _routeError(settings);
      default:
        return _routeError(settings);
    }
  }
}

class _RouteErrorScreen extends StatelessWidget {
  const _RouteErrorScreen({required this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, size: 44),
                const SizedBox(height: 16),
                Text(
                  'Unable to open this screen',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  routeName == null
                      ? 'The route is not available.'
                      : 'The route "$routeName" was opened with missing or invalid data.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: const Text('Go back'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
