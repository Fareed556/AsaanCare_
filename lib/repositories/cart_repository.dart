// BACKEND SWAP: When backend is ready, create
// ApiCartRepository implementing CartRepository,
// inject it instead of LocalCartRepository, and
// no other file needs to change.

import '../models/medicine.dart';

abstract class CartRepository {
  Future<List<CartItem>> getCartItems();

  Future<void> addToCart(String medicineId, int qty);

  Future<void> removeFromCart(String medicineId);

  Future<void> updateQuantity(String medicineId, int qty);

  Future<void> clearCart();

  Future<double> getCartTotal();
}
