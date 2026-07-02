// BACKEND SWAP: When backend is ready, create
// ApiWalletRepository implementing WalletRepository,
// inject it instead of LocalWalletRepository, and
// no other file needs to change.

import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/dummy_payment_methods.dart';
import '../data/dummy_wallet_transactions.dart';
import '../models/health_data.dart';
import '../models/wallet.dart';
import 'wallet_repository.dart';

class LocalWalletRepository implements WalletRepository {
  LocalWalletRepository({this._prefs});

  SharedPreferences? _prefs;

  static const _balanceKey = 'wallet_balance_v1';
  static const _transactionsKey = 'wallet_transactions_v1';
  static const _paymentMethodsKey = 'wallet_payment_methods_v1';

  /// Serializes balance mutations to prevent double-tap race conditions.
  Future<void> _mutationQueue = Future<void>.value();

  Future<SharedPreferences> get _store async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<T> _runSerialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _mutationQueue = _mutationQueue.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  Future<double> _readBalance() async {
    final prefs = await _store;
    if (!prefs.containsKey(_balanceKey)) {
      await prefs.setDouble(_balanceKey, WalletTransactionsData.initialBalance);
      return WalletTransactionsData.initialBalance;
    }
    return prefs.getDouble(_balanceKey) ?? 0;
  }

  Future<void> _writeBalance(double balance) async {
    final prefs = await _store;
    await prefs.setDouble(_balanceKey, balance);
  }

  Future<List<WalletTransaction>> _loadTransactions() async {
    final prefs = await _store;
    final raw = prefs.getString(_transactionsKey);
    if (raw == null || raw.isEmpty) {
      final seeded =
          List<WalletTransaction>.from(WalletTransactionsData.transactions);
      await _saveTransactions(seeded);
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return List<WalletTransaction>.from(WalletTransactionsData.transactions);
      }
      final items = decoded
          .whereType<Map>()
          .map((e) => WalletTransaction.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return items.isEmpty
          ? List<WalletTransaction>.from(WalletTransactionsData.transactions)
          : items;
    } catch (_) {
      return List<WalletTransaction>.from(WalletTransactionsData.transactions);
    }
  }

  Future<void> _saveTransactions(List<WalletTransaction> transactions) async {
    final prefs = await _store;
    await prefs.setString(
      _transactionsKey,
      jsonEncode(transactions.map((t) => t.toJson()).toList()),
    );
  }

  Future<List<SavedPaymentMethod>> _loadPaymentMethods() async {
    final prefs = await _store;
    final raw = prefs.getString(_paymentMethodsKey);
    if (raw == null || raw.isEmpty) {
      final seeded =
          List<SavedPaymentMethod>.from(PaymentMethodsData.methods);
      await _savePaymentMethods(seeded);
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return List<SavedPaymentMethod>.from(PaymentMethodsData.methods);
      }
      final items = decoded
          .whereType<Map>()
          .map((e) =>
              SavedPaymentMethod.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return items.isEmpty
          ? List<SavedPaymentMethod>.from(PaymentMethodsData.methods)
          : items;
    } catch (_) {
      return List<SavedPaymentMethod>.from(PaymentMethodsData.methods);
    }
  }

  Future<void> _savePaymentMethods(List<SavedPaymentMethod> methods) async {
    final prefs = await _store;
    await prefs.setString(
      _paymentMethodsKey,
      jsonEncode(methods.map((m) => m.toJson()).toList()),
    );
  }

  @override
  Future<double> getBalance() => _readBalance();

  @override
  Future<WalletTransaction> topUp(double amount, String paymentMethodId) {
    return _runSerialized(() async {
      if (amount <= 0) {
        throw ArgumentError('Top-up amount must be positive.');
      }
      final methods = await _loadPaymentMethods();
      if (!methods.any((m) => m.id == paymentMethodId)) {
        throw ArgumentError('Payment method not found.');
      }

      final balance = await _readBalance();
      await _writeBalance(balance + amount);

      final transaction = WalletTransaction(
        id: newId(),
        date: DateTime.now(),
        title: 'Wallet Top Up',
        subtitle: _formatDate(DateTime.now()),
        amount: amount,
        status: WalletTransactionStatus.completed,
        relatedType: WalletTransactionRelatedType.topUp,
      );

      final transactions = await _loadTransactions();
      transactions.insert(0, transaction);
      await _saveTransactions(transactions);
      return transaction;
    });
  }

  @override
  Future<WalletTransaction> debit(
    double amount,
    String title,
    WalletTransactionRelatedType relatedType,
  ) {
    return _runSerialized(() async {
      if (amount <= 0) {
        throw ArgumentError('Debit amount must be positive.');
      }
      final balance = await _readBalance();
      if (balance < amount) {
        throw StateError('Insufficient wallet balance.');
      }
      await _writeBalance(balance - amount);

      final transaction = WalletTransaction(
        id: newId(),
        date: DateTime.now(),
        title: title,
        subtitle: _formatDate(DateTime.now()),
        amount: -amount,
        status: WalletTransactionStatus.completed,
        relatedType: relatedType,
      );

      final transactions = await _loadTransactions();
      transactions.insert(0, transaction);
      await _saveTransactions(transactions);
      return transaction;
    });
  }

  @override
  Future<List<WalletTransaction>> getTransactions() => _loadTransactions();

  @override
  Future<List<SavedPaymentMethod>> getSavedPaymentMethods() =>
      _loadPaymentMethods();

  @override
  Future<SavedPaymentMethod> addPaymentMethod({
    required PaymentMethodType type,
    required String label,
  }) async {
    final methods = await _loadPaymentMethods();
    final method = SavedPaymentMethod(
      id: newId(),
      type: type,
      label: label.trim(),
      isDefault: methods.isEmpty,
    );
    methods.add(method);
    await _savePaymentMethods(methods);
    return method;
  }

  @override
  Future<void> setDefaultPaymentMethod(String id) async {
    final methods = await _loadPaymentMethods();
    final updated = methods
        .map((m) => m.copyWith(isDefault: m.id == id))
        .toList();
    if (!updated.any((m) => m.isDefault)) return;
    await _savePaymentMethods(updated);
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }
}
