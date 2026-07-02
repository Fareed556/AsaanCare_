import 'consultation_option.dart';

enum DoctorAvailability { availableToday, availableTomorrow, busy }

class Doctor {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.qualification,
    required this.yearsExperience,
    required this.rating,
    required this.reviewCount,
    required this.consultationFee,
    required this.availability,
    required this.imageUrl,
    required this.about,
    required this.patientCount,
    required this.recommendationPercent,
    required this.isPmdcVerified,
    required this.isVerifiedDoctor,
    required this.pmdcNumber,
    required this.languages,
    required this.services,
    required this.hospitalName,
    required this.hospitalAddress,
    required this.hospitalPhone,
    required this.latitude,
    required this.longitude,
    required this.consultationOptions,
    required this.availableTimeSlots,
    required this.unavailableTimeSlots,
    this.isTopRated = false,
    this.distanceFromUser,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String specialty;
  final String qualification;
  final int yearsExperience;
  final double rating;
  final int reviewCount;
  final int consultationFee;
  final DoctorAvailability availability;
  final String imageUrl;
  final String about;
  final int patientCount;
  final int recommendationPercent;
  final bool isPmdcVerified;
  final bool isVerifiedDoctor;
  final String pmdcNumber;
  final List<String> languages;
  final List<String> services;
  final String hospitalName;
  final String hospitalAddress;
  final String hospitalPhone;
  final double latitude;
  final double longitude;
  final List<ConsultationOption> consultationOptions;
  final List<String> availableTimeSlots;
  final List<String> unavailableTimeSlots;
  final bool isTopRated;
  final double? distanceFromUser;
  final bool isFavorite;

  bool get supportsVideoConsult => consultationOptions
      .any((o) => o.type == ConsultationOptionType.video);

  bool get supportsInClinic =>
      consultationOptions.any((o) => o.type == ConsultationOptionType.clinic);

  bool get supportsChat =>
      consultationOptions.any((o) => o.type == ConsultationOptionType.chat);

  String get formattedPatientCount {
    if (patientCount >= 1000) {
      final thousands = patientCount / 1000;
      if (patientCount % 1000 == 0) {
        return '${patientCount ~/ 1000}K+';
      }
      final text = thousands.toStringAsFixed(1);
      return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}K+';
    }
    return '$patientCount+';
  }

  String get formattedRecommendationPercent => '$recommendationPercent%';

  String? get formattedDistance {
    if (distanceFromUser == null) return null;
    return '${distanceFromUser!.toStringAsFixed(1)} km away';
  }

  Doctor copyWith({
    String? id,
    String? name,
    String? specialty,
    String? qualification,
    int? yearsExperience,
    double? rating,
    int? reviewCount,
    int? consultationFee,
    DoctorAvailability? availability,
    String? imageUrl,
    String? about,
    int? patientCount,
    int? recommendationPercent,
    bool? isPmdcVerified,
    bool? isVerifiedDoctor,
    String? pmdcNumber,
    List<String>? languages,
    List<String>? services,
    String? hospitalName,
    String? hospitalAddress,
    String? hospitalPhone,
    double? latitude,
    double? longitude,
    List<ConsultationOption>? consultationOptions,
    List<String>? availableTimeSlots,
    List<String>? unavailableTimeSlots,
    bool? isTopRated,
    double? distanceFromUser,
    bool? isFavorite,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      qualification: qualification ?? this.qualification,
      yearsExperience: yearsExperience ?? this.yearsExperience,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      consultationFee: consultationFee ?? this.consultationFee,
      availability: availability ?? this.availability,
      imageUrl: imageUrl ?? this.imageUrl,
      about: about ?? this.about,
      patientCount: patientCount ?? this.patientCount,
      recommendationPercent:
          recommendationPercent ?? this.recommendationPercent,
      isPmdcVerified: isPmdcVerified ?? this.isPmdcVerified,
      isVerifiedDoctor: isVerifiedDoctor ?? this.isVerifiedDoctor,
      pmdcNumber: pmdcNumber ?? this.pmdcNumber,
      languages: languages ?? this.languages,
      services: services ?? this.services,
      hospitalName: hospitalName ?? this.hospitalName,
      hospitalAddress: hospitalAddress ?? this.hospitalAddress,
      hospitalPhone: hospitalPhone ?? this.hospitalPhone,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      consultationOptions: consultationOptions ?? this.consultationOptions,
      availableTimeSlots: availableTimeSlots ?? this.availableTimeSlots,
      unavailableTimeSlots:
          unavailableTimeSlots ?? this.unavailableTimeSlots,
      isTopRated: isTopRated ?? this.isTopRated,
      distanceFromUser: distanceFromUser ?? this.distanceFromUser,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
