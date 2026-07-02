// BACKEND SWAP: When backend is ready, create
// ApiPharmacyOrdersRepository implementing PharmacyOrdersRepository,
// inject it instead of LocalPharmacyOrdersRepository, and
// no other file needs to change.

import '../models/medicine.dart';
import '../models/pharmacy_order.dart';

abstract class PharmacyOrdersRepository {
  Future<PharmacyOrder> createOrder(
    List<CartItem> cartItems,
    String paymentMethodId,
  );

  Future<List<PharmacyOrder>> getOrders();

  Future<PharmacyOrder?> getOrderById(String id);

  Future<PharmacyOrder> updateOrderStatus(
    String id,
    PharmacyOrderStatus status,
  );
}
