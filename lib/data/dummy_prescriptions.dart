import '../models/prescription.dart';

class PrescriptionsData {
  PrescriptionsData._();

  static String _avatarFor(String name) =>
      'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=EAF6FF&color=2563FF&size=200';

  static final List<Prescription> prescriptions = [
    Prescription(
      id: 'rx-1',
      patientName: 'Sana Khan',
      patientAge: 28,
      patientGender: 'Female',
      doctorName: 'Dr. Ahmed Raza',
      doctorQualification: 'MBBS, FCPS (Medicine)',
      doctorSpecialty: 'General Physician',
      doctorPmdcNumber: '123456-P',
      doctorIsVerified: true,
      prescriptionDate: DateTime(2026, 6, 28),
      diagnosis: 'Viral Fever',
      symptoms: 'Fever, Headache, Body Pain, Fatigue',
      notes:
          'Patient presents with high-grade fever and myalgia consistent with viral infection. Advised symptomatic treatment and adequate hydration. Monitor temperature twice daily.',
      medicines: [
        PrescriptionMedicine(
          id: 'rxm-1',
          name: 'Panadol 500mg',
          genericName: 'Paracetamol',
          dosage: '1 Tablet',
          frequency: '3 Times Daily',
          durationDays: 5,
          foodTiming: PrescriptionFoodTiming.afterFood,
          morningCount: 1,
          afternoonCount: 1,
          nightCount: 1,
          imageUrl: _avatarFor('Panadol 500mg'),
        ),
        PrescriptionMedicine(
          id: 'rxm-2',
          name: 'Augmentin 625mg',
          genericName: 'Amoxicillin + Clavulanic Acid',
          dosage: '1 Tablet',
          frequency: '2 Times Daily',
          durationDays: 5,
          foodTiming: PrescriptionFoodTiming.afterFood,
          morningCount: 1,
          afternoonCount: 0,
          nightCount: 1,
          imageUrl: _avatarFor('Augmentin 625mg'),
        ),
        PrescriptionMedicine(
          id: 'rxm-3',
          name: 'Cetirizine 10mg',
          genericName: 'Cetirizine',
          dosage: '1 Tablet',
          frequency: 'Once Daily',
          durationDays: 5,
          foodTiming: PrescriptionFoodTiming.afterFood,
          morningCount: 0,
          afternoonCount: 0,
          nightCount: 1,
          imageUrl: _avatarFor('Cetirizine 10mg'),
        ),
      ],
      tests: const [
        PrescriptionTest(id: 'rxt-1', name: 'CBC'),
        PrescriptionTest(id: 'rxt-2', name: 'Blood Sugar Fasting'),
      ],
      advice: const [
        'Drink plenty of fluids and rest adequately.',
        'Take complete rest for at least 3 days.',
        'Avoid cold beverages and heavy meals.',
        'Return immediately if fever persists beyond 5 days.',
      ],
      followUpDate: DateTime(2026, 7, 7),
      followUpDoctorName: 'Dr. Ahmed Raza',
    ),
  ];

  static Prescription? findById(String id) {
    try {
      return prescriptions.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
