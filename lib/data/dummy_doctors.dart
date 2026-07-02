import '../constants/app_image_assets.dart';
import '../models/consultation_option.dart';
import '../models/doctor.dart';

const _video1500 = ConsultationOption(
  type: ConsultationOptionType.video,
  price: 1500,
  durationLabel: '20 mins',
);
const _clinic1500 = ConsultationOption(
  type: ConsultationOptionType.clinic,
  price: 1500,
  durationLabel: 'At Hospital',
);
const _chat800 = ConsultationOption(
  type: ConsultationOptionType.chat,
  price: 800,
  durationLabel: 'Text Chat',
);
const _video1200 = ConsultationOption(
  type: ConsultationOptionType.video,
  price: 1200,
  durationLabel: '20 mins',
);
const _clinic1200 = ConsultationOption(
  type: ConsultationOptionType.clinic,
  price: 1200,
  durationLabel: 'At Hospital',
);
const _video2000 = ConsultationOption(
  type: ConsultationOptionType.video,
  price: 2000,
  durationLabel: '25 mins',
);
const _clinic2000 = ConsultationOption(
  type: ConsultationOptionType.clinic,
  price: 2000,
  durationLabel: 'At Hospital',
);
const _clinic1000 = ConsultationOption(
  type: ConsultationOptionType.clinic,
  price: 1000,
  durationLabel: 'At Hospital',
);
const _video1300 = ConsultationOption(
  type: ConsultationOptionType.video,
  price: 1300,
  durationLabel: '20 mins',
);
const _clinic1300 = ConsultationOption(
  type: ConsultationOptionType.clinic,
  price: 1300,
  durationLabel: 'At Hospital',
);
const _video1600 = ConsultationOption(
  type: ConsultationOptionType.video,
  price: 1600,
  durationLabel: '20 mins',
);
const _clinic1600 = ConsultationOption(
  type: ConsultationOptionType.clinic,
  price: 1600,
  durationLabel: 'At Hospital',
);
const _chat900 = ConsultationOption(
  type: ConsultationOptionType.chat,
  price: 900,
  durationLabel: 'Text Chat',
);
const _clinic1100 = ConsultationOption(
  type: ConsultationOptionType.clinic,
  price: 1100,
  durationLabel: 'At Hospital',
);

class DoctorsData {
  DoctorsData._();

  static final List<Doctor> doctors = [
    Doctor(
      id: '1',
      name: 'Dr. Sarah Khan',
      specialty: 'Cardiologist',
      qualification: 'DM Cardiology, FCPS',
      yearsExperience: 10,
      rating: 4.8,
      reviewCount: 320,
      consultationFee: 1500,
      availability: DoctorAvailability.availableToday,
      imageUrl: AppImageAssets.doctorSarah,
      about:
          'Expert in heart diseases, angioplasty, ECG, stress test and preventive cardiology. Dr. Sarah Khan has performed 1000+ successful cardiac procedures with a patient-first approach.',
      patientCount: 15000,
      recommendationPercent: 98,
      isPmdcVerified: true,
      isVerifiedDoctor: true,
      pmdcNumber: '54321-P',
      languages: ['English', 'Urdu', 'Punjabi'],
      services: ['Heart Disease', 'Angioplasty', 'ECG', 'Consultation'],
      hospitalName: 'Doctors Hospital, Lahore',
      hospitalAddress: '15-Km, Main Ferozepur Road, Lahore',
      hospitalPhone: '+92 42 111 222 333',
      latitude: 31.4714,
      longitude: 74.3185,
      consultationOptions: [_video1500, _clinic1500, _chat800],
      availableTimeSlots: [
        '09:30 AM',
        '10:30 AM',
        '12:00 PM',
        '02:30 PM',
        '04:00 PM',
        '06:30 PM',
      ],
      unavailableTimeSlots: ['04:00 PM', '06:30 PM'],
      isTopRated: true,
      distanceFromUser: 2.4,
    ),
    Doctor(
      id: '2',
      name: 'Dr. Faisal Naseer',
      specialty: 'Dermatologist',
      qualification: 'MBBS, MD',
      yearsExperience: 8,
      rating: 4.6,
      reviewCount: 210,
      consultationFee: 1200,
      availability: DoctorAvailability.availableTomorrow,
      imageUrl: AppImageAssets.doctorFaisal,
      about:
          'Dr. Faisal Naseer specializes in medical and cosmetic dermatology, helping patients manage acne, eczema, and skin allergies with modern treatment plans tailored to each skin type.',
      patientCount: 9200,
      recommendationPercent: 96,
      isPmdcVerified: true,
      isVerifiedDoctor: true,
      pmdcNumber: '41298-K',
      languages: ['English', 'Urdu'],
      services: ['Acne Treatment', 'Skin Allergy', 'Cosmetic Care', 'Consultation'],
      hospitalName: 'SkinCare Clinic, Karachi',
      hospitalAddress: 'Block 5, Clifton, Karachi',
      hospitalPhone: '+92 21 3587 4521',
      latitude: 24.8138,
      longitude: 67.0299,
      consultationOptions: [_video1200, _clinic1200],
      availableTimeSlots: [
        '11:00 AM',
        '01:00 PM',
        '03:30 PM',
        '05:00 PM',
      ],
      unavailableTimeSlots: ['01:00 PM'],
    ),
    Doctor(
      id: '3',
      name: 'Dr. Ayesha Malik',
      specialty: 'Gynecologist',
      qualification: 'MBBS, FCPS',
      yearsExperience: 12,
      rating: 4.9,
      reviewCount: 410,
      consultationFee: 1800,
      availability: DoctorAvailability.availableToday,
      imageUrl: AppImageAssets.doctorAyesha,
      about:
          'Dr. Ayesha Malik provides compassionate women\'s health care, from routine checkups to prenatal guidance, in a comfortable and supportive environment trusted by thousands of patients.',
      patientCount: 18000,
      recommendationPercent: 99,
      isPmdcVerified: true,
      isVerifiedDoctor: true,
      pmdcNumber: '38765-S',
      languages: ['English', 'Urdu', 'Punjabi'],
      services: ['Prenatal Care', 'Fertility', 'Ultrasound', 'Consultation'],
      hospitalName: 'Liaquat National Hospital, Karachi',
      hospitalAddress: 'National Stadium Road, Karachi',
      hospitalPhone: '+92 21 3441 2345',
      latitude: 24.8912,
      longitude: 67.0781,
      consultationOptions: [_clinic2000, _chat900],
      availableTimeSlots: [
        '09:30 AM',
        '11:30 AM',
        '02:00 PM',
        '04:30 PM',
        '06:00 PM',
      ],
      unavailableTimeSlots: ['06:00 PM'],
    ),
    Doctor(
      id: '4',
      name: 'Dr. Usman Ali',
      specialty: 'Neurologist',
      qualification: 'MBBS, MRCP',
      yearsExperience: 15,
      rating: 4.7,
      reviewCount: 185,
      consultationFee: 2000,
      availability: DoctorAvailability.busy,
      imageUrl: AppImageAssets.doctorUsman,
      about:
          'Dr. Usman Ali is an experienced neurologist treating migraines, epilepsy, and nerve disorders using evidence-based diagnostics and personalized care plans for complex neurological cases.',
      patientCount: 11000,
      recommendationPercent: 97,
      isPmdcVerified: true,
      isVerifiedDoctor: true,
      pmdcNumber: '29876-L',
      languages: ['English', 'Urdu'],
      services: ['Migraine Care', 'Epilepsy', 'Nerve Study', 'Consultation'],
      hospitalName: 'Aga Khan University Hospital, Karachi',
      hospitalAddress: 'Stadium Road, Karachi',
      hospitalPhone: '+92 21 3493 0051',
      latitude: 24.8917,
      longitude: 67.0742,
      consultationOptions: [_video2000, _clinic2000],
      availableTimeSlots: [
        '10:00 AM',
        '12:30 PM',
        '03:00 PM',
        '05:30 PM',
      ],
      unavailableTimeSlots: ['10:00 AM', '05:30 PM'],
    ),
    Doctor(
      id: '5',
      name: 'Dr. Hina Shah',
      specialty: 'General Physician',
      qualification: 'MBBS',
      yearsExperience: 6,
      rating: 4.5,
      reviewCount: 142,
      consultationFee: 1000,
      availability: DoctorAvailability.availableToday,
      imageUrl: AppImageAssets.doctorHina,
      about:
          'Dr. Hina Shah offers primary care for families, managing common illnesses, chronic conditions, and routine health screenings with a friendly and approachable style.',
      patientCount: 6500,
      recommendationPercent: 95,
      isPmdcVerified: true,
      isVerifiedDoctor: false,
      pmdcNumber: '52109-H',
      languages: ['English', 'Urdu', 'Punjabi', 'Sindhi'],
      services: ['Fever Care', 'Diabetes', 'BP Check', 'Consultation'],
      hospitalName: 'Civil Hospital, Hyderabad',
      hospitalAddress: 'Auto Bhan Road, Hyderabad',
      hospitalPhone: '+92 22 920 1234',
      latitude: 25.3792,
      longitude: 68.3682,
      consultationOptions: [_clinic1000],
      availableTimeSlots: [
        '09:00 AM',
        '11:00 AM',
        '01:30 PM',
        '04:00 PM',
        '06:00 PM',
      ],
      unavailableTimeSlots: ['09:00 AM'],
    ),
    Doctor(
      id: '6',
      name: 'Dr. Bilal Ahmed',
      specialty: 'Pediatrician',
      qualification: 'MBBS, DCH',
      yearsExperience: 9,
      rating: 4.8,
      reviewCount: 275,
      consultationFee: 1300,
      availability: DoctorAvailability.availableTomorrow,
      imageUrl: AppImageAssets.doctorBilal,
      about:
          'Dr. Bilal Ahmed cares for infants and children, focusing on growth monitoring, vaccinations, and early intervention for developmental concerns with a gentle bedside manner.',
      patientCount: 12500,
      recommendationPercent: 98,
      isPmdcVerified: true,
      isVerifiedDoctor: true,
      pmdcNumber: '45612-B',
      languages: ['English', 'Urdu', 'Punjabi'],
      services: ['Child Vaccines', 'Growth Check', 'Nutrition', 'Consultation'],
      hospitalName: 'Children Hospital, Lahore',
      hospitalAddress: 'Ferozepur Road, Lahore',
      hospitalPhone: '+92 42 992 04561',
      latitude: 31.5204,
      longitude: 74.3587,
      consultationOptions: [_video1300, _clinic1300],
      availableTimeSlots: [
        '10:00 AM',
        '12:00 PM',
        '02:30 PM',
        '05:00 PM',
      ],
      unavailableTimeSlots: ['02:30 PM', '05:00 PM'],
      distanceFromUser: 5.1,
    ),
    Doctor(
      id: '7',
      name: 'Dr. Zara Siddiqui',
      specialty: 'Cardiologist',
      qualification: 'MBBS, FCPS',
      yearsExperience: 11,
      rating: 4.7,
      reviewCount: 198,
      consultationFee: 1600,
      availability: DoctorAvailability.availableToday,
      imageUrl: AppImageAssets.doctorZara,
      about:
          'Dr. Zara Siddiqui is a cardiologist known for clear communication and thorough follow-up, helping patients manage hypertension, arrhythmias, and long-term heart health.',
      patientCount: 10200,
      recommendationPercent: 97,
      isPmdcVerified: true,
      isVerifiedDoctor: true,
      pmdcNumber: '33421-Z',
      languages: ['English', 'Urdu'],
      services: ['Hypertension', 'Heart Disease', 'Stress Test', 'Consultation'],
      hospitalName: 'Shaukat Khanum Hospital, Lahore',
      hospitalAddress: '7-A Block R-3, Johar Town, Lahore',
      hospitalPhone: '+92 42 3590 5000',
      latitude: 31.4673,
      longitude: 74.2676,
      consultationOptions: [_video1600, _clinic1600, _chat900],
      availableTimeSlots: [
        '10:30 AM',
        '01:00 PM',
        '03:30 PM',
        '05:00 PM',
        '07:00 PM',
      ],
      unavailableTimeSlots: ['07:00 PM'],
      isTopRated: true,
      distanceFromUser: 8.3,
    ),
    Doctor(
      id: '8',
      name: 'Dr. Kamran Hussain',
      specialty: 'Dermatologist',
      qualification: 'MBBS, DDV',
      yearsExperience: 7,
      rating: 4.4,
      reviewCount: 156,
      consultationFee: 1100,
      availability: DoctorAvailability.busy,
      imageUrl: AppImageAssets.doctorKamran,
      about:
          'Dr. Kamran Hussain treats a wide range of skin conditions and offers practical advice for long-term skin wellness, sun protection, and cosmetic dermatology procedures.',
      patientCount: 4800,
      recommendationPercent: 94,
      isPmdcVerified: false,
      isVerifiedDoctor: false,
      pmdcNumber: '61234-M',
      languages: ['Urdu', 'Punjabi'],
      services: ['Eczema', 'Hair Loss', 'Laser Therapy', 'Consultation'],
      hospitalName: 'Sukkur Medical Centre, Sukkur',
      hospitalAddress: 'Minara Road, Sukkur',
      hospitalPhone: '+92 71 931 0456',
      latitude: 27.7052,
      longitude: 68.8574,
      consultationOptions: [_clinic1100],
      availableTimeSlots: [
        '11:30 AM',
        '02:00 PM',
        '04:30 PM',
        '06:00 PM',
      ],
      unavailableTimeSlots: ['11:30 AM', '06:00 PM'],
    ),
  ];

  static List<String> get specialties {
    return doctors.map((d) => d.specialty).toSet().toList()..sort();
  }

  static List<Doctor> filter({
    String specialty = 'All',
    String searchQuery = '',
  }) {
    final query = searchQuery.trim().toLowerCase();
    return doctors.where((doctor) {
      final matchesSpecialty =
          specialty == 'All' || doctor.specialty == specialty;
      final matchesSearch = query.isEmpty ||
          doctor.name.toLowerCase().contains(query) ||
          doctor.specialty.toLowerCase().contains(query);
      return matchesSpecialty && matchesSearch;
    }).toList();
  }

  static void toggleFavorite(String id) {
    final index = doctors.indexWhere((d) => d.id == id);
    if (index == -1) return;
    doctors[index] = doctors[index].copyWith(
      isFavorite: !doctors[index].isFavorite,
    );
  }

  static Doctor? findById(String id) {
    try {
      return doctors.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }
}
