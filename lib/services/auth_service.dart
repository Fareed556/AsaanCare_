import 'dart:math';

import 'package:flutter/foundation.dart';

import '../config/dev_auth_credentials.dart';

enum OtpPurpose { registration, forgotPassword }

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const String testEmail = DevAuthCredentials.testEmail;
  static const String testPassword = DevAuthCredentials.testPassword;

  String? registeredPhone;
  String? registeredEmail;
  String? registeredPassword;
  String? registeredName;
  String? registeredGender;
  DateTime? registeredDateOfBirth;
  bool isVerified = false;
  String? _pendingOtp;

  String get displayName => registeredName ?? 'User';

  /// Issues a one-time code for OTP screens. In debug builds uses a fixed code
  /// for local QA; in release builds generates a random code (requires SMS API).
  String issueOtp() {
    _pendingOtp = kDebugMode ? '123456' : _generateOtp();
    return _pendingOtp!;
  }

  bool verifyOtp(String code) {
    final entered = code.trim();
    if (entered.length != 6 || _pendingOtp == null) return false;
    final valid = entered == _pendingOtp;
    if (valid) _pendingOtp = null;
    return valid;
  }

  void clearPendingOtp() => _pendingOtp = null;

  String _generateOtp() {
    final value = 100000 + Random.secure().nextInt(900000);
    return value.toString();
  }

  void saveRegistration({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String gender,
    required DateTime dateOfBirth,
  }) {
    registeredName = name.trim();
    registeredPhone = phone.trim();
    registeredEmail = email.trim();
    registeredPassword = password;
    registeredGender = gender.trim();
    registeredDateOfBirth = dateOfBirth;
    isVerified = false;
    issueOtp();
  }

  void markVerified() {
    isVerified = true;
  }

  bool login(String identifier, String password) {
    final id = identifier.trim();
    final emailId = id.toLowerCase();

    if (kDebugMode &&
        emailId == DevAuthCredentials.testEmail &&
        password == DevAuthCredentials.testPassword) {
      return true;
    }

    if (!isVerified) return false;

    final phoneMatch = registeredPhone == id;
    final emailMatch = registeredEmail?.toLowerCase() == emailId;
    return (phoneMatch || emailMatch) && registeredPassword == password;
  }

  bool accountExistsByPhone(String phone) {
    return isVerified && registeredPhone == phone.trim();
  }

  bool accountExistsByEmail(String email) {
    return isVerified &&
        registeredEmail?.toLowerCase() == email.trim().toLowerCase();
  }

  void resetPassword(String newPassword) {
    registeredPassword = newPassword;
  }

  /// Clears in-memory registration state (e.g. on logout in production builds).
  void clearRegistrationState() {
    registeredPhone = null;
    registeredEmail = null;
    registeredPassword = null;
    registeredName = null;
    registeredGender = null;
    registeredDateOfBirth = null;
    isVerified = false;
    _pendingOtp = null;
  }
}

class OtpVerifyArgs {
  const OtpVerifyArgs({
    required this.phone,
    required this.email,
    this.purpose = OtpPurpose.registration,
  });

  final String phone;
  final String email;
  final OtpPurpose purpose;
}

class ForgotPasswordArgs {
  const ForgotPasswordArgs({
    required this.phone,
    required this.email,
  });

  final String phone;
  final String email;
}
