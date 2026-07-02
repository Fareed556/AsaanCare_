import 'health_data.dart';

enum PaymentMethodType {
  visa,
  mastercard,
  jazzcash,
  easypaisa,
  bankTransfer,
}

enum WalletTransactionStatus { completed, pending, failed }

enum WalletTransactionRelatedType {
  consultation,
  labTest,
  medicineOrder,
  topUp,
  refund,
}

String _readString(Map<String, dynamic> json, String key, String fallback) {
  final value = json[key];
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

double _readDouble(Map<String, dynamic> json, String key, double fallback) {
  final value = json[key];
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? fallback;
  return fallback;
}

bool _readBool(Map<String, dynamic> json, String key, bool fallback) {
  final value = json[key];
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  return fallback;
}

DateTime _readDate(Map<String, dynamic> json, String key, DateTime fallback) {
  final value = json[key];
  if (value is DateTime) return dateOnly(value);
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return dateOnly(parsed);
  }
  return dateOnly(fallback);
}

T _readEnum<T extends Enum>(List<T> values, Object? value, T fallback) {
  final name = value?.toString();
  if (name == null) return fallback;
  for (final item in values) {
    if (item.name == name) return item;
  }
  return fallback;
}

class SavedPaymentMethod {
  const SavedPaymentMethod({
    required this.id,
    required this.type,
    required this.label,
    required this.isDefault,
  });

  final String id;
  final PaymentMethodType type;
  final String label;
  final bool isDefault;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'label': label,
        'isDefault': isDefault,
      };

  factory SavedPaymentMethod.fromJson(Map<String, dynamic> json) =>
      SavedPaymentMethod(
        id: _readString(json, 'id', newId()),
        type: _readEnum(
          PaymentMethodType.values,
          json['type'],
          PaymentMethodType.visa,
        ),
        label: _readString(json, 'label', ''),
        isDefault: _readBool(json, 'isDefault', false),
      );

  SavedPaymentMethod copyWith({
    String? id,
    PaymentMethodType? type,
    String? label,
    bool? isDefault,
  }) =>
      SavedPaymentMethod(
        id: id ?? this.id,
        type: type ?? this.type,
        label: label ?? this.label,
        isDefault: isDefault ?? this.isDefault,
      );
}

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.status,
    required this.relatedType,
  });

  final String id;
  final DateTime date;
  final String title;
  final String subtitle;
  final double amount;
  final WalletTransactionStatus status;
  final WalletTransactionRelatedType relatedType;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'title': title,
        'subtitle': subtitle,
        'amount': amount,
        'status': status.name,
        'relatedType': relatedType.name,
      };

  factory WalletTransaction.fromJson(Map<String, dynamic> json) =>
      WalletTransaction(
        id: _readString(json, 'id', newId()),
        date: _readDate(json, 'date', DateTime.now()),
        title: _readString(json, 'title', 'Transaction'),
        subtitle: _readString(json, 'subtitle', ''),
        amount: _readDouble(json, 'amount', 0),
        status: _readEnum(
          WalletTransactionStatus.values,
          json['status'],
          WalletTransactionStatus.completed,
        ),
        relatedType: _readEnum(
          WalletTransactionRelatedType.values,
          json['relatedType'],
          WalletTransactionRelatedType.topUp,
        ),
      );
}
