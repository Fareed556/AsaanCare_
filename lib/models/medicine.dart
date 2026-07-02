import 'health_data.dart';

enum MedicineCategory {
  painRelief,
  diabetes,
  heart,
  bloodPressure,
  vitamins,
  babyCare,
  personalCare,
  medicalDevices,
  firstAid,
}

String _readString(Map<String, dynamic> json, String key, String fallback) {
  final value = json[key];
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

int _readInt(Map<String, dynamic> json, String key, int fallback) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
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

T _readEnum<T extends Enum>(List<T> values, Object? value, T fallback) {
  final name = value?.toString();
  if (name == null) return fallback;
  for (final item in values) {
    if (item.name == name) return item;
  }
  return fallback;
}

class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.genericName,
    required this.brand,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.sideEffects,
    required this.dosageInfo,
    required this.requiresPrescription,
    required this.stock,
  });

  final String id;
  final String name;
  final String genericName;
  final String brand;
  final MedicineCategory category;
  final double price;
  final String imageUrl;
  final String description;
  final String sideEffects;
  final String dosageInfo;
  final bool requiresPrescription;
  final int stock;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'genericName': genericName,
        'brand': brand,
        'category': category.name,
        'price': price,
        'imageUrl': imageUrl,
        'description': description,
        'sideEffects': sideEffects,
        'dosageInfo': dosageInfo,
        'requiresPrescription': requiresPrescription,
        'stock': stock,
      };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
        id: _readString(json, 'id', newId()),
        name: _readString(json, 'name', 'Medicine'),
        genericName: _readString(json, 'genericName', ''),
        brand: _readString(json, 'brand', ''),
        category: _readEnum(
          MedicineCategory.values,
          json['category'],
          MedicineCategory.painRelief,
        ),
        price: _readDouble(json, 'price', 0),
        imageUrl: _readString(json, 'imageUrl', ''),
        description: _readString(json, 'description', ''),
        sideEffects: _readString(json, 'sideEffects', ''),
        dosageInfo: _readString(json, 'dosageInfo', ''),
        requiresPrescription: _readBool(json, 'requiresPrescription', false),
        stock: _readInt(json, 'stock', 0),
      );
}

class CartItem {
  const CartItem({
    required this.medicineId,
    required this.quantity,
  });

  final String medicineId;
  final int quantity;

  Map<String, dynamic> toJson() => {
        'medicineId': medicineId,
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        medicineId: _readString(json, 'medicineId', ''),
        quantity: _readInt(json, 'quantity', 1).clamp(1, 999).toInt(),
      );

  CartItem copyWith({String? medicineId, int? quantity}) => CartItem(
        medicineId: medicineId ?? this.medicineId,
        quantity: quantity ?? this.quantity,
      );
}
