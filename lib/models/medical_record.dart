import 'dart:typed_data';

import 'package:flutter/material.dart';

enum MedicalRecordType { report, prescription, lab, other }

class MedicalRecord {
  const MedicalRecord({
    required this.id,
    required this.title,
    required this.type,
    required this.date,
    required this.fileSizeLabel,
    required this.fileType,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    this.fileBytes,
    this.mimeType,
    this.filePath,
  });

  final String id;
  final String title;
  final MedicalRecordType type;
  final DateTime date;
  final String fileSizeLabel;
  final String fileType;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final Uint8List? fileBytes;
  final String? mimeType;
  final String? filePath;

  bool get isUploaded =>
      fileBytes != null && fileBytes!.isNotEmpty;

  MedicalRecord copyWith({
    String? id,
    String? title,
    MedicalRecordType? type,
    DateTime? date,
    String? fileSizeLabel,
    String? fileType,
    IconData? icon,
    Color? iconColor,
    Color? iconBackground,
    Uint8List? fileBytes,
    String? mimeType,
    String? filePath,
  }) {
    return MedicalRecord(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      date: date ?? this.date,
      fileSizeLabel: fileSizeLabel ?? this.fileSizeLabel,
      fileType: fileType ?? this.fileType,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      iconBackground: iconBackground ?? this.iconBackground,
      fileBytes: fileBytes ?? this.fileBytes,
      mimeType: mimeType ?? this.mimeType,
      filePath: filePath ?? this.filePath,
    );
  }
}
