// BACKEND SWAP: When backend is ready, create
// ApiWalletRepository implementing WalletRepository,
// inject it instead of LocalWalletRepository, and
// no other file needs to change.

import '../models/wallet.dart';

abstract class WalletRepository {
  Future<double> getBalance();

  Future<WalletTransaction> topUp(double amount, String paymentMethodId);

  Future<WalletTransaction> debit(
    double amount,
    String title,
    WalletTransactionRelatedType relatedType,
  );

  Future<List<WalletTransaction>> getTransactions();

  Future<List<SavedPaymentMethod>> getSavedPaymentMethods();

  Future<SavedPaymentMethod> addPaymentMethod({
    required PaymentMethodType type,
    required String label,
  });

  Future<void> setDefaultPaymentMethod(String id);
}
