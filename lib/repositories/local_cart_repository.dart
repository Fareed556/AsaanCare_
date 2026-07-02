// BACKEND SWAP: When backend is ready, create
// ApiCartRepository implementing CartRepository,
// inject it instead of LocalCartRepository, and
// no other file needs to change.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/medicine.dart';
import 'cart_repository.dart';
import 'medicines_repository.dart';

class LocalCartRepository implements CartRepository {
  LocalCartRepository({
    required this._medicinesRepository,
    this._prefs,
  });

  final MedicinesRepository _medicinesRepository;
  SharedPreferences? _prefs;

  static const _storageKey = 'pharmacy_cart_v1';

  Future<SharedPreferences> get _store async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<List<CartItem>> _loadCart() async {
    final prefs = await _store;
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e)))
          .where((item) => item.medicineId.isNotEmpty && item.quantity > 0)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveCart(List<CartItem> items) async {
    final prefs = await _store;
    await prefs.setString(
      _storageKey,
      jsonEncode(items.map((i) => i.toJson()).toList()),
    );
  }

  @override
  Future<List<CartItem>> getCartItems() => _loadCart();

  @override
  Future<void> addToCart(String medicineId, int qty) async {
    final safeQty = qty.clamp(1, 999);
    final items = await _loadCart();
    final index = items.indexWhere((i) => i.medicineId == medicineId);
    if (index != -1) {
      items[index] = items[index].copyWith(
        quantity: (items[index].quantity + safeQty).clamp(1, 999),
      );
    } else {
      items.add(CartItem(medicineId: medicineId, quantity: safeQty));
    }
    await _saveCart(items);
  }

  @override
  Future<void> removeFromCart(String medicineId) async {
    final items = await _loadCart();
    items.removeWhere((i) => i.medicineId == medicineId);
    await _saveCart(items);
  }

  @override
  Future<void> updateQuantity(String medicineId, int qty) async {
    if (qty <= 0) {
      await removeFromCart(medicineId);
      return;
    }
    final items = await _loadCart();
    final index = items.indexWhere((i) => i.medicineId == medicineId);
    if (index == -1) return;
    items[index] = items[index].copyWith(quantity: qty.clamp(1, 999));
    await _saveCart(items);
  }

  @override
  Future<void> clearCart() async {
    final prefs = await _store;
    await prefs.remove(_storageKey);
  }

  @override
  Future<double> getCartTotal() async {
    final items = await _loadCart();
    var total = 0.0;
    for (final item in items) {
      final medicine = await _medicinesRepository.getMedicineById(item.medicineId);
      if (medicine != null) {
        total += medicine.price * item.quantity;
      }
    }
    return total;
  }
}
