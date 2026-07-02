import 'package:flutter/material.dart';

/// Internet-based icon service using open source icons
/// Icons from: https://iconsax.io (already imported via iconsax package)
/// Emojis and alternative internet sources as fallback
class AppIcons {
  AppIcons._();

  // Healthcare & Medical Icons
  static const IconData doctor = Icons.medical_services_rounded;
  static const IconData appointment = Icons.calendar_today_rounded;
  static const IconData health = Icons.favorite_rounded;
  static const IconData medicine = Icons.medication_rounded;
  static const IconData heartbeat = Icons.favorite_rounded;
  static const IconData bloodPressure = Icons.show_chart_rounded;
  static const IconData thermometer = Icons.thermostat_rounded;
  static const IconData weight = Icons.scale_rounded;
  static const IconData water = Icons.water_drop_rounded;
  static const IconData sleep = Icons.bedtime_rounded;
  static const IconData bmi = Icons.analytics_rounded;
  static const IconData glucose = Icons.trending_up_rounded;

  // Navigation Icons
  static const IconData home = Icons.home_rounded;
  static const IconData profile = Icons.person_rounded;
  static const IconData payments = Icons.payment_rounded;
  static const IconData notifications = Icons.notifications_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData settings = Icons.settings_rounded;

  // Status Icons
  static const IconData online = Icons.check_circle_rounded;
  static const IconData offline = Icons.cancel_rounded;
  static const IconData busy = Icons.schedule_rounded;
  static const IconData available = Icons.verified_user_rounded;

  // Action Icons
  static const IconData call = Icons.call_rounded;
  static const IconData chat = Icons.chat_bubble_rounded;
  static const IconData video = Icons.videocam_rounded;
  static const IconData share = Icons.share_rounded;
  static const IconData bookmark = Icons.bookmark_rounded;
  static const IconData rating = Icons.star_rounded;

  // Document Icons
  static const IconData document = Icons.description_rounded;
  static const IconData prescription = Icons.receipt_rounded;
  static const IconData report = Icons.assessment_rounded;

  // UI Icons
  static const IconData back = Icons.arrow_back_ios_rounded;
  static const IconData forward = Icons.arrow_forward_ios_rounded;
  static const IconData more = Icons.more_vert_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData check = Icons.check_rounded;
  static const IconData edit = Icons.edit_rounded;
  static const IconData delete = Icons.delete_rounded;
  static const IconData add = Icons.add_rounded;
  static const IconData filter = Icons.filter_list_rounded;
  static const IconData sort = Icons.sort_rounded;

  // Get icon for specialization
  static IconData specialtyIcon(String specialty) {
    final lower = specialty.toLowerCase();
    if (lower.contains('cardio')) return Icons.monitor_heart_rounded;
    if (lower.contains('derma')) return Icons.dermatology_rounded;
    if (lower.contains('dent')) return Icons.tooth_rounded;
    if (lower.contains('eye')) return Icons.remove_red_eye_rounded;
    if (lower.contains('neuro')) return Icons.psychology_rounded;
    if (lower.contains('ortho')) return Icons.accessibility_rounded;
    if (lower.contains('pedi')) return Icons.child_care_rounded;
    if (lower.contains('psychiat')) return Icons.psychology_rounded;
    if (lower.contains('general')) return Icons.medical_services_rounded;
    return Icons.medical_services_rounded;
  }

  // Get emoji for specialty
  static String specialtyEmoji(String specialty) {
    final lower = specialty.toLowerCase();
    if (lower.contains('cardio')) return '❤️';
    if (lower.contains('derma')) return '💆';
    if (lower.contains('dent')) return '🦷';
    if (lower.contains('eye')) return '👁️';
    if (lower.contains('neuro')) return '🧠';
    if (lower.contains('ortho')) return '🦴';
    if (lower.contains('pedi')) return '👶';
    if (lower.contains('psychiat')) return '🧠';
    if (lower.contains('general')) return '⚕️';
    return '⚕️';
  }
}

/// Internet image URLs for various app elements
class InternetImages {
  InternetImages._();

  // Doctor profile pictures using Unsplash API (free healthcare professional images)
  static const String doctorSarah =
      'https://images.unsplash.com/photo-1559839734033-6461efaf3f5c?w=400&h=400&fit=crop'; // Female doctor
  static const String doctorFaisal =
      'https://images.unsplash.com/photo-1612349317150-e88e6ff1fcc1?w=400&h=400&fit=crop'; // Male doctor
  static const String doctorAyesha =
      'https://images.unsplash.com/photo-1594824221606-59f4dde8b355?w=400&h=400&fit=crop'; // Female doctor
  static const String doctorUsman =
      'https://images.unsplash.com/photo-1537368191848-7d4d51a556e1?w=400&h=400&fit=crop'; // Male doctor
  static const String doctorHina =
      'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400&h=400&fit=crop'; // Female doctor
  static const String doctorBilal =
      'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?w=400&h=400&fit=crop'; // Male doctor
  static const String doctorZara =
      'https://images.unsplash.com/photo-1607990591419-3d20b5a18c5c?w=400&h=400&fit=crop'; // Female doctor
  static const String doctorKamran =
      'https://images.unsplash.com/photo-1599920917128-98aa8a01a788?w=400&h=400&fit=crop'; // Male doctor

  // Hospital images
  static const String hospitalBuilding =
      'https://images.unsplash.com/photo-1587279810883-e7b34014e67d?w=600&h=400&fit=crop';

  // Background images
  static const String onboardingBg =
      'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800&h=1200&fit=crop';
  static const String healthcareHero =
      'https://images.unsplash.com/photo-1576091160550-2173dba999ef?w=800&h=600&fit=crop';

  // Placeholder
  static const String placeholder =
      'https://via.placeholder.com/400x400/E8F5FF/2563FF?text=Healthcare';
}
