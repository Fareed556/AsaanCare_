/// Demo-only credentials for local development and QA.
///
/// Replace with a secure auth backend before production release.
/// Do not commit real user passwords to source control in production builds.
abstract final class DevAuthCredentials {
  static const String testEmail = 'fareed@gmail.com';
  static const String testPassword = 'ahmed@2';
}
