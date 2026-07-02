/// Image sources used by app content. Remote avatars use ui-avatars.com for
/// CORS-safe loading on Flutter web.
/// Doctor images from Unsplash (free, open source healthcare professional images)
class AppImageAssets {
  AppImageAssets._();

  static String avatarFor(String name) =>
      'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=EAF6FF&color=2563FF&size=200';

  static String patientAvatarFor(String name) =>
      avatarFor(name.trim().isEmpty ? 'Patient' : name);

  static String get patientAvatar => patientAvatarFor('Patient');

  // Doctor profile pictures from Unsplash (open source, free to use)
  static String get doctorSarah =>
      'https://images.unsplash.com/photo-1559839734033-6461efaf3f5c?w=400&h=400&fit=crop';
  static String get doctorFaisal =>
      'https://images.unsplash.com/photo-1612349317150-e88e6ff1fcc1?w=400&h=400&fit=crop';
  static String get doctorAyesha =>
      'https://images.unsplash.com/photo-1594824221606-59f4dde8b355?w=400&h=400&fit=crop';
  static String get doctorUsman =>
      'https://images.unsplash.com/photo-1537368191848-7d4d51a556e1?w=400&h=400&fit=crop';
  static String get doctorHina =>
      'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400&h=400&fit=crop';
  static String get doctorBilal =>
      'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?w=400&h=400&fit=crop';
  static String get doctorZara =>
      'https://images.unsplash.com/photo-1607990591419-3d20b5a18c5c?w=400&h=400&fit=crop';
  static String get doctorKamran =>
      'https://images.unsplash.com/photo-1599920917128-98aa8a01a788?w=400&h=400&fit=crop';
}
