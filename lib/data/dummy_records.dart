import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../models/medical_record.dart';
import '../theme/app_colors.dart';

// Decorative record-type colors not yet in AppColors.
const Color recordRed = Color(0xFFE53935);
const Color recordRedBg = Color(0xFFFFEBEE);
const Color recordTeal = Color(0xFF00897B);
const Color recordTealBg = Color(0xFFE0F2F1);
const Color recordDark = Color(0xFF162F75);
const Color recordDarkBg = Color(0xFFE8EEF9);

class MedicalRecordsData {
  MedicalRecordsData._();

  static const List<String> filterTabs = [
    'All',
    'Reports',
    'Prescriptions',
    'Lab',
    'Other',
  ];

  static List<MedicalRecord> get seedRecords => [
        MedicalRecord(
          id: '1',
          title: 'Blood Test Report',
          type: MedicalRecordType.lab,
          date: DateTime(2025, 5, 10),
          fileSizeLabel: '2.4 MB',
          fileType: 'PDF',
          icon: Iconsax.document_text,
          iconColor: recordRed,
          iconBackground: recordRedBg,
        ),
        MedicalRecord(
          id: '2',
          title: 'Chest X-Ray',
          type: MedicalRecordType.report,
          date: DateTime(2025, 4, 28),
          fileSizeLabel: '5.1 MB',
          fileType: 'PDF',
          icon: Iconsax.scan,
          iconColor: recordDark,
          iconBackground: recordDarkBg,
        ),
        MedicalRecord(
          id: '3',
          title: 'Prescription',
          type: MedicalRecordType.prescription,
          date: DateTime(2025, 5, 2),
          fileSizeLabel: '0.8 MB',
          fileType: 'PDF',
          icon: Iconsax.health,
          iconColor: recordTeal,
          iconBackground: recordTealBg,
        ),
        MedicalRecord(
          id: '4',
          title: 'MRI Report',
          type: MedicalRecordType.report,
          date: DateTime(2025, 3, 15),
          fileSizeLabel: '8.6 MB',
          fileType: 'PDF',
          icon: Iconsax.cpu,
          iconColor: recordDark,
          iconBackground: recordDarkBg,
        ),
        MedicalRecord(
          id: '5',
          title: 'Vaccination Card',
          type: MedicalRecordType.other,
          date: DateTime(2025, 1, 20),
          fileSizeLabel: '1.2 MB',
          fileType: 'PDF',
          icon: Iconsax.verify,
          iconColor: AppColors.primary,
          iconBackground: AppColors.lightBlue,
        ),
        MedicalRecord(
          id: '6',
          title: 'Lipid Profile Lab',
          type: MedicalRecordType.lab,
          date: DateTime(2025, 2, 8),
          fileSizeLabel: '1.9 MB',
          fileType: 'PDF',
          icon: Iconsax.microscope,
          iconColor: recordRed,
          iconBackground: recordRedBg,
        ),
      ];

  static MedicalRecordType typeFromExtension(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return MedicalRecordType.report;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return MedicalRecordType.other;
      default:
        return MedicalRecordType.other;
    }
  }

  static String fileTypeFromExtension(String extension) {
    return extension.toUpperCase();
  }

  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0.0 MB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  static IconData iconForType(MedicalRecordType type) {
    switch (type) {
      case MedicalRecordType.report:
        return Iconsax.document_text;
      case MedicalRecordType.prescription:
        return Iconsax.health;
      case MedicalRecordType.lab:
        return Iconsax.microscope;
      case MedicalRecordType.other:
        return Iconsax.gallery;
    }
  }

  static Color iconColorForType(MedicalRecordType type) {
    switch (type) {
      case MedicalRecordType.report:
        return recordDark;
      case MedicalRecordType.prescription:
        return recordTeal;
      case MedicalRecordType.lab:
        return recordRed;
      case MedicalRecordType.other:
        return AppColors.primary;
    }
  }

  static Color iconBackgroundForType(MedicalRecordType type) {
    switch (type) {
      case MedicalRecordType.report:
        return recordDarkBg;
      case MedicalRecordType.prescription:
        return recordTealBg;
      case MedicalRecordType.lab:
        return recordRedBg;
      case MedicalRecordType.other:
        return AppColors.lightBlue;
    }
  }

  static String mimeFromExtension(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      default:
        return 'application/octet-stream';
    }
  }

  static List<MedicalRecord> filter(List<MedicalRecord> records, String tab) {
    if (tab == 'All') return records;
    return records.where((record) {
      switch (tab) {
        case 'Reports':
          return record.type == MedicalRecordType.report;
        case 'Prescriptions':
          return record.type == MedicalRecordType.prescription;
        case 'Lab':
          return record.type == MedicalRecordType.lab;
        case 'Other':
          return record.type == MedicalRecordType.other;
        default:
          return true;
      }
    }).toList();
  }
}
