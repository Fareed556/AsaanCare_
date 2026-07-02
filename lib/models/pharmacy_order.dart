import 'health_data.dart';
import 'medicine.dart';

enum PharmacyOrderStatus {
  pending,
  accepted,
  preparing,
  packed,
  outForDelivery,
  delivered,
  cancelled,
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

DateTime _readDateTime(Map<String, dynamic> json, String key, DateTime fallback) {
  final value = json[key];
  if (value is DateTime) return value;
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  return fallback;
}

T _readEnum<T extends Enum>(List<T> values, Object? value, T fallback) {
  final name = value?.toString();
  if (name == null) return fallback;
  for (final item in values) {
    if (item.name == name) return item;
  }
  return fallback;
}

class PharmacyOrder {
  const PharmacyOrder({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.deliveryFee,
    required this.status,
    required this.createdAt,
    required this.paymentMethodId,
  });

  final String id;
  final List<CartItem> items;
  final double totalAmount;
  final double deliveryFee;
  final PharmacyOrderStatus status;
  final DateTime createdAt;
  final String paymentMethodId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'items': items.map((i) => i.toJson()).toList(),
        'totalAmount': totalAmount,
        'deliveryFee': deliveryFee,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'paymentMethodId': paymentMethodId,
      };

  factory PharmacyOrder.fromJson(Map<String, dynamic> json) => PharmacyOrder(
        id: _readString(json, 'id', newId()),
        items: (json['items'] is List ? json['items'] as List<dynamic> : [])
            .whereType<Map>()
            .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        totalAmount: _readDouble(json, 'totalAmount', 0),
        deliveryFee: _readDouble(json, 'deliveryFee', 0),
        status: _readEnum(
          PharmacyOrderStatus.values,
          json['status'],
          PharmacyOrderStatus.pending,
        ),
        createdAt: _readDateTime(json, 'createdAt', DateTime.now()),
        paymentMethodId: _readString(json, 'paymentMethodId', ''),
      );

  PharmacyOrder copyWith({
    String? id,
    List<CartItem>? items,
    double? totalAmount,
    double? deliveryFee,
    PharmacyOrderStatus? status,
    DateTime? createdAt,
    String? paymentMethodId,
  }) =>
      PharmacyOrder(
        id: id ?? this.id,
        items: items ?? this.items,
        totalAmount: totalAmount ?? this.totalAmount,
        deliveryFee: deliveryFee ?? this.deliveryFee,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      );
}
