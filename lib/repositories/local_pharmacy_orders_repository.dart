// BACKEND SWAP: When backend is ready, create
// ApiPharmacyOrdersRepository implementing PharmacyOrdersRepository,
// inject it instead of LocalPharmacyOrdersRepository, and
// no other file needs to change.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/health_data.dart';
import '../models/medicine.dart';
import '../models/pharmacy_order.dart';
import 'medicines_repository.dart';
import 'pharmacy_orders_repository.dart';

class LocalPharmacyOrdersRepository implements PharmacyOrdersRepository {
  LocalPharmacyOrdersRepository({
    required this._medicinesRepository,
    this._prefs,
  });

  final MedicinesRepository _medicinesRepository;
  SharedPreferences? _prefs;

  static const _storageKey = 'pharmacy_orders_v1';
  static const _deliveryFee = 99.0;
  static const _freeDeliveryThreshold = 499.0;

  Future<SharedPreferences> get _store async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<List<PharmacyOrder>> _loadOrders() async {
    final prefs = await _store;
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((e) => PharmacyOrder.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveOrders(List<PharmacyOrder> orders) async {
    final prefs = await _store;
    await prefs.setString(
      _storageKey,
      jsonEncode(orders.map((o) => o.toJson()).toList()),
    );
  }

  Future<double> _calculateSubtotal(List<CartItem> items) async {
    var total = 0.0;
    for (final item in items) {
      final medicine =
          await _medicinesRepository.getMedicineById(item.medicineId);
      if (medicine != null) {
        total += medicine.price * item.quantity;
      }
    }
    return total;
  }

  double _deliveryFeeForSubtotal(double subtotal) =>
      subtotal >= _freeDeliveryThreshold ? 0 : _deliveryFee;

  @override
  Future<PharmacyOrder> createOrder(
    List<CartItem> cartItems,
    String paymentMethodId,
  ) async {
    if (cartItems.isEmpty) {
      throw StateError('Cannot create order with an empty cart.');
    }

    final subtotal = await _calculateSubtotal(cartItems);
    final deliveryFee = _deliveryFeeForSubtotal(subtotal);
    final order = PharmacyOrder(
      id: newId(),
      items: List<CartItem>.from(cartItems),
      totalAmount: subtotal + deliveryFee,
      deliveryFee: deliveryFee,
      status: PharmacyOrderStatus.pending,
      createdAt: DateTime.now(),
      paymentMethodId: paymentMethodId,
    );

    final orders = await _loadOrders();
    orders.insert(0, order);
    await _saveOrders(orders);
    return order;
  }

  @override
  Future<List<PharmacyOrder>> getOrders() async {
    final orders = await _loadOrders();
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  @override
  Future<PharmacyOrder?> getOrderById(String id) async {
    final orders = await _loadOrders();
    try {
      return orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<PharmacyOrder> updateOrderStatus(
    String id,
    PharmacyOrderStatus status,
  ) async {
    final orders = await _loadOrders();
    final index = orders.indexWhere((o) => o.id == id);
    if (index == -1) {
      throw StateError('Order not found.');
    }
    final updated = orders[index].copyWith(status: status);
    orders[index] = updated;
    await _saveOrders(orders);
    return updated;
  }
}
