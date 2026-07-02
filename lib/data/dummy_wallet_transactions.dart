import '../models/wallet.dart';

class WalletTransactionsData {
  WalletTransactionsData._();

  static const double initialBalance = 2450;

  static final List<WalletTransaction> transactions = [
    WalletTransaction(
      id: 'wt-1',
      date: DateTime(2025, 5, 12),
      title: 'Dr. Sarah Khan',
      subtitle: '12 May 2025',
      amount: -1500,
      status: WalletTransactionStatus.completed,
      relatedType: WalletTransactionRelatedType.consultation,
    ),
    WalletTransaction(
      id: 'wt-2',
      date: DateTime(2025, 5, 10),
      title: 'Lab Test Payment',
      subtitle: '10 May 2025',
      amount: -1200,
      status: WalletTransactionStatus.completed,
      relatedType: WalletTransactionRelatedType.labTest,
    ),
    WalletTransaction(
      id: 'wt-3',
      date: DateTime(2025, 5, 8),
      title: 'Medicine Order',
      subtitle: '08 May 2025',
      amount: -650,
      status: WalletTransactionStatus.completed,
      relatedType: WalletTransactionRelatedType.medicineOrder,
    ),
  ];
}
