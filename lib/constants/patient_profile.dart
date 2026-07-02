import '../services/auth_service.dart';

/// Shared dummy patient profile used on Home and Profile screens.
class PatientProfile {
  PatientProfile._();

  static String get name => AuthService.instance.displayName;

  static String get avatarUrl {
    final name = Uri.encodeComponent(AuthService.instance.displayName);
    return 'https://ui-avatars.com/api/?name=$name&background=2563FF&color=fff&size=200';
  }
}
