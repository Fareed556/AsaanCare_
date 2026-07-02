import '../models/medicine.dart';

class MedicinesData {
  MedicinesData._();

  static String _avatarFor(String name) =>
      'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=EAF6FF&color=2563FF&size=200';

  static final List<Medicine> medicines = [
    Medicine(
      id: 'med-1',
      name: 'Paracetamol 650mg',
      genericName: 'Paracetamol',
      brand: 'Generic',
      category: MedicineCategory.painRelief,
      price: 18,
      imageUrl: _avatarFor('Paracetamol 650mg'),
      description: 'Fast-acting fever and pain relief tablet.',
      sideEffects: 'Rare nausea or skin rash at high doses.',
      dosageInfo: '1 tablet every 6–8 hours as needed.',
      requiresPrescription: false,
      stock: 120,
    ),
    Medicine(
      id: 'med-2',
      name: 'Panadol 500mg',
      genericName: 'Paracetamol',
      brand: 'GSK',
      category: MedicineCategory.painRelief,
      price: 120,
      imageUrl: _avatarFor('Panadol 500mg'),
      description: 'Trusted paracetamol for fever, headache, and body pain.',
      sideEffects: 'Generally well tolerated; avoid overdose.',
      dosageInfo: '1 tablet 3 times daily after food.',
      requiresPrescription: false,
      stock: 85,
    ),
    Medicine(
      id: 'med-3',
      name: 'Calcium + D3',
      genericName: 'Calcium Carbonate + Cholecalciferol',
      brand: 'Cal-D',
      category: MedicineCategory.vitamins,
      price: 32,
      imageUrl: _avatarFor('Calcium + D3'),
      description: 'Bone health supplement with vitamin D3.',
      sideEffects: 'Mild constipation or bloating.',
      dosageInfo: '1 tablet daily with meals.',
      requiresPrescription: false,
      stock: 60,
    ),
    Medicine(
      id: 'med-4',
      name: 'Omega 3 Capsule',
      genericName: 'Fish Oil',
      brand: 'NutriLife',
      category: MedicineCategory.vitamins,
      price: 45,
      imageUrl: _avatarFor('Omega 3 Capsule'),
      description: 'Heart and brain health omega-3 supplement.',
      sideEffects: 'Fishy aftertaste or mild stomach upset.',
      dosageInfo: '1 capsule daily after breakfast.',
      requiresPrescription: false,
      stock: 40,
    ),
    Medicine(
      id: 'med-5',
      name: 'Augmentin 625mg',
      genericName: 'Amoxicillin + Clavulanic Acid',
      brand: 'GSK',
      category: MedicineCategory.painRelief,
      price: 280,
      imageUrl: _avatarFor('Augmentin 625mg'),
      description: 'Broad-spectrum antibiotic for bacterial infections.',
      sideEffects: 'Diarrhea, nausea, or allergic reaction.',
      dosageInfo: '1 tablet twice daily after food.',
      requiresPrescription: true,
      stock: 35,
    ),
    Medicine(
      id: 'med-6',
      name: 'Cetirizine 10mg',
      genericName: 'Cetirizine',
      brand: 'Generic',
      category: MedicineCategory.painRelief,
      price: 55,
      imageUrl: _avatarFor('Cetirizine 10mg'),
      description: 'Antihistamine for allergy and cold symptoms.',
      sideEffects: 'Drowsiness or dry mouth.',
      dosageInfo: '1 tablet once daily at night.',
      requiresPrescription: false,
      stock: 90,
    ),
    Medicine(
      id: 'med-7',
      name: 'Metformin 500mg',
      genericName: 'Metformin',
      brand: 'Generic',
      category: MedicineCategory.diabetes,
      price: 95,
      imageUrl: _avatarFor('Metformin 500mg'),
      description: 'First-line oral medication for type 2 diabetes.',
      sideEffects: 'GI upset; take with food.',
      dosageInfo: '1 tablet twice daily with meals.',
      requiresPrescription: true,
      stock: 50,
    ),
    Medicine(
      id: 'med-8',
      name: 'Amlodipine 5mg',
      genericName: 'Amlodipine',
      brand: 'Generic',
      category: MedicineCategory.bloodPressure,
      price: 75,
      imageUrl: _avatarFor('Amlodipine 5mg'),
      description: 'Calcium channel blocker for hypertension.',
      sideEffects: 'Ankle swelling or dizziness.',
      dosageInfo: '1 tablet once daily in the morning.',
      requiresPrescription: true,
      stock: 45,
    ),
    Medicine(
      id: 'med-9',
      name: 'Aspirin 75mg',
      genericName: 'Acetylsalicylic Acid',
      brand: 'Generic',
      category: MedicineCategory.heart,
      price: 42,
      imageUrl: _avatarFor('Aspirin 75mg'),
      description: 'Low-dose aspirin for cardiovascular protection.',
      sideEffects: 'Stomach irritation; avoid if bleeding risk.',
      dosageInfo: '1 tablet once daily after food.',
      requiresPrescription: true,
      stock: 70,
    ),
    Medicine(
      id: 'med-10',
      name: 'Johnson Baby Lotion',
      genericName: 'Moisturizing Lotion',
      brand: 'Johnson\'s',
      category: MedicineCategory.babyCare,
      price: 350,
      imageUrl: _avatarFor('Johnson Baby Lotion'),
      description: 'Gentle moisturizing lotion for baby skin.',
      sideEffects: 'Discontinue if irritation occurs.',
      dosageInfo: 'Apply to clean skin as needed.',
      requiresPrescription: false,
      stock: 25,
    ),
    Medicine(
      id: 'med-11',
      name: 'Dettol Antiseptic',
      genericName: 'Chloroxylenol',
      brand: 'Dettol',
      category: MedicineCategory.personalCare,
      price: 180,
      imageUrl: _avatarFor('Dettol Antiseptic'),
      description: 'Antiseptic liquid for wound cleaning.',
      sideEffects: 'Avoid contact with eyes.',
      dosageInfo: 'Dilute as directed on label.',
      requiresPrescription: false,
      stock: 55,
    ),
    Medicine(
      id: 'med-12',
      name: 'Digital BP Monitor',
      genericName: 'Blood Pressure Monitor',
      brand: 'Omron',
      category: MedicineCategory.medicalDevices,
      price: 4500,
      imageUrl: _avatarFor('Digital BP Monitor'),
      description: 'Automatic upper-arm blood pressure monitor.',
      sideEffects: 'N/A — medical device.',
      dosageInfo: 'Use per device manual.',
      requiresPrescription: false,
      stock: 12,
    ),
    Medicine(
      id: 'med-13',
      name: 'Band-Aid Pack',
      genericName: 'Adhesive Bandages',
      brand: 'Band-Aid',
      category: MedicineCategory.firstAid,
      price: 65,
      imageUrl: _avatarFor('Band-Aid Pack'),
      description: 'Assorted adhesive bandages for minor cuts.',
      sideEffects: 'Remove if skin irritation develops.',
      dosageInfo: 'Apply to clean, dry wound.',
      requiresPrescription: false,
      stock: 100,
    ),
    Medicine(
      id: 'med-14',
      name: 'Vitamin C 500mg',
      genericName: 'Ascorbic Acid',
      brand: 'NutriLife',
      category: MedicineCategory.vitamins,
      price: 28,
      imageUrl: _avatarFor('Vitamin C 500mg'),
      description: 'Immune support vitamin C chewable tablet.',
      sideEffects: 'High doses may cause stomach upset.',
      dosageInfo: '1 tablet daily.',
      requiresPrescription: false,
      stock: 80,
    ),
    Medicine(
      id: 'med-15',
      name: 'ORS Sachet',
      genericName: 'Oral Rehydration Salts',
      brand: 'WHO Formula',
      category: MedicineCategory.firstAid,
      price: 15,
      imageUrl: _avatarFor('ORS Sachet'),
      description: 'Rehydration salts for diarrhea and dehydration.',
      sideEffects: 'Use correct dilution to avoid hypernatremia.',
      dosageInfo: 'Dissolve 1 sachet in 1 litre clean water.',
      requiresPrescription: false,
      stock: 200,
    ),
    Medicine(
      id: 'med-16',
      name: 'Ibuprofen 400mg',
      genericName: 'Ibuprofen',
      brand: 'Generic',
      category: MedicineCategory.painRelief,
      price: 22,
      imageUrl: _avatarFor('Ibuprofen 400mg'),
      description: 'Anti-inflammatory pain reliever.',
      sideEffects: 'Stomach upset; take with food.',
      dosageInfo: '1 tablet every 8 hours as needed.',
      requiresPrescription: false,
      stock: 95,
    ),
  ];

  static Medicine? findById(String id) {
    try {
      return medicines.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  static Medicine? findByName(String name) {
    final query = name.trim().toLowerCase();
    try {
      return medicines.firstWhere(
        (m) =>
            m.name.toLowerCase() == query ||
            m.genericName.toLowerCase() == query,
      );
    } catch (_) {
      return null;
    }
  }

  static List<Medicine> getByCategory(MedicineCategory? category) {
    if (category == null) return List<Medicine>.from(medicines);
    return medicines.where((m) => m.category == category).toList();
  }

  static List<Medicine> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List<Medicine>.from(medicines);
    return medicines
        .where(
          (m) =>
              m.name.toLowerCase().contains(q) ||
              m.genericName.toLowerCase().contains(q) ||
              m.brand.toLowerCase().contains(q),
        )
        .toList();
  }

  static List<Medicine> get popular => medicines.take(6).toList();
}
