import 'dart:convert';
import 'dart:typed_data';

import '../data/dummy_records.dart';
import '../models/medical_record.dart';

abstract final class MedicalRecordCodec {
  static Map<String, dynamic> toJson(MedicalRecord record) {
    return {
      'id': record.id,
      'title': record.title,
      'type': record.type.name,
      'date': record.date.toIso8601String(),
      'fileSizeLabel': record.fileSizeLabel,
      'fileType': record.fileType,
      if (record.mimeType != null) 'mimeType': record.mimeType,
      if (record.filePath != null) 'filePath': record.filePath,
      if (record.fileBytes != null && record.fileBytes!.isNotEmpty)
        'fileBytes': base64Encode(record.fileBytes!),
    };
  }

  static MedicalRecord? fromJson(Map<String, dynamic> json) {
    try {
      final typeName = json['type'] as String?;
      if (typeName == null) return null;
      final type = MedicalRecordType.values.byName(typeName);
      final dateRaw = json['date'] as String?;
      if (dateRaw == null) return null;

      Uint8List? bytes;
      final encoded = json['fileBytes'] as String?;
      if (encoded != null && encoded.isNotEmpty) {
        bytes = base64Decode(encoded);
      }

      return MedicalRecord(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? 'Record',
        type: type,
        date: DateTime.parse(dateRaw),
        fileSizeLabel: json['fileSizeLabel'] as String? ?? '0.0 MB',
        fileType: json['fileType'] as String? ?? 'PDF',
        icon: MedicalRecordsData.iconForType(type),
        iconColor: MedicalRecordsData.iconColorForType(type),
        iconBackground: MedicalRecordsData.iconBackgroundForType(type),
        fileBytes: bytes,
        mimeType: json['mimeType'] as String?,
        filePath: json['filePath'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}
