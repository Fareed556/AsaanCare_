import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/wallet.dart';
import '../../repositories/local_wallet_repository.dart';
import '../../repositories/wallet_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/page_transitions.dart';
import '../../utils/route_visibility.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/scale_tap.dart';
import '../../widgets/common/section_card.dart';
import 'add_payment_method_screen.dart';
import 'top_up_screen.dart';

class PaymentsScreen extends StatefulWidget {
  PaymentsScreen({super.key, WalletRepository? walletRepository})
      : _walletRepository = walletRepository ?? LocalWalletRepository();

  final WalletRepository _walletRepository;

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen>
    with TabVisibilityMixin {
  double _balance = 0;
  List<SavedPaymentMethod> _methods = [];
  List<WalletTransaction> _transactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void onTabVisibilityChanged(bool visible) {
    if (visible) _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    try {
      final results = await Future.wait([
        widget._walletRepository.getBalance(),
        widget._walletRepository.getSavedPaymentMethods(),
        widget._walletRepository.getTransactions(),
      ]);
      if (!mounted) return;
      setState(() {
        _balance = results[0] as double;
        _methods = results[1] as List<SavedPaymentMethod>;
        _transactions = results[2] as List<WalletTransaction>;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      AppSnackBar.error(context, "Couldn't load payment data");
    }
  }

  Future<void> _openTopUp() async {
    final toppedUp = await Navigator.push<bool>(
      context,
      PageTransitions.smooth(
        TopUpScreen(walletRepository: widget._walletRepository),
        const RouteSettings(name: '/top-up'),
      ),
    );
    if (toppedUp == true) await _load();
  }

  Future<void> _openAddPaymentMethod() async {
    final added = await Navigator.push<bool>(
      context,
      PageTransitions.smooth(
        AddPaymentMethodScreen(walletRepository: widget._walletRepository),
        const RouteSettings(name: '/add-payment-method'),
      ),
    );
    if (added == true) await _load();
  }

  Future<void> _setDefault(String id) async {
    if (_methods.any((m) => m.id == id && m.isDefault)) return;
    try {
      await widget._walletRepository.setDefaultPaymentMethod(id);
      await _load();
      if (mounted) AppSnackBar.success(context, 'Default payment method updated');
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, "Couldn't update default payment method");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _loading
            ? Center(child: AppLoading.indicator())
            : RefreshIndicator(
                onRefresh: _load,
                color: AppColors.primary,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          AppSpacing.md,
                          AppSpacing.screenHorizontal,
                          0,
                        ),
                        child: Text(
                          'Payments',
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          AppSpacing.lg,
                          AppSpacing.screenHorizontal,
                          0,
                        ),
                        child: StaggeredEntrance(
                          index: 0,
                          child: _WalletBalanceCard(
                            balance: _balance,
                            onTopUp: _openTopUp,
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          AppSpacing.sectionGap,
                          AppSpacing.screenHorizontal,
                          AppSpacing.md,
                        ),
                        child: StaggeredEntrance(
                          index: 1,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Payment Methods',
                                  style: AppTextStyles.sectionTitle,
                                ),
                              ),
                              ScaleTap(
                                onTap: _openAddPaymentMethod,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.lightBlue,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Iconsax.add,
                                        size: 16,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Add',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_methods.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenHorizontal,
                          ),
                          child: SectionCard(
                            child: Text(
                              'No payment methods yet. Tap Add to save one.',
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final method = _methods[index];
                            return Padding(
                              padding: EdgeInsets.fromLTRB(
                                AppSpacing.screenHorizontal,
                                0,
                                AppSpacing.screenHorizontal,
                                index == _methods.length - 1
                                    ? 0
                                    : AppSpacing.sm,
                              ),
                              child: StaggeredEntrance(
                                index: index + 2,
                                child: _PaymentMethodTile(
                                  method: method,
                                  onTap: () => _setDefault(method.id),
                                ),
                              ),
                            );
                          },
                          childCount: _methods.length,
                        ),
                      ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          AppSpacing.sectionGap,
                          AppSpacing.screenHorizontal,
                          AppSpacing.md,
                        ),
                        child: StaggeredEntrance(
                          index: _methods.length + 2,
                          child: Text(
                            'Recent Transactions',
                            style: AppTextStyles.sectionTitle,
                          ),
                        ),
                      ),
                    ),
                    if (_transactions.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenHorizontal,
                          ),
                          child: SectionCard(
                            child: Text(
                              'No transactions yet.',
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final tx = _transactions[index];
                            return Padding(
                              padding: EdgeInsets.fromLTRB(
                                AppSpacing.screenHorizontal,
                                0,
                                AppSpacing.screenHorizontal,
                                index == _transactions.length - 1
                                    ? AppSpacing.xxl
                                    : AppSpacing.sm,
                              ),
                              child: StaggeredEntrance(
                                index: index + _methods.length + 3,
                                child: _TransactionTile(transaction: tx),
                              ),
                            );
                          },
                          childCount: _transactions.length,
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _WalletBalanceCard extends StatelessWidget {
  const _WalletBalanceCard({
    required this.balance,
    required this.onTopUp,
  });

  final double balance;
  final VoidCallback onTopUp;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Iconsax.wallet_3,
                  color: AppColors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                'Wallet Balance',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Rs. ${balance.toStringAsFixed(0)}',
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppColors.white,
              height: 1.1,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ScaleTap(
            onTap: onTopUp,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm + 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                'Top Up',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.method,
    required this.onTap,
  });

  final SavedPaymentMethod method;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconFor(method.type),
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_titleFor(method), style: AppTextStyles.bodyMedium),
                Text(method.label, style: AppTextStyles.caption),
              ],
            ),
          ),
          if (method.isDefault)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + 2,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Default',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.green,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.amount >= 0;
    final amountColor = isCredit ? AppColors.green : AppColors.danger;
    final prefix = isCredit ? '+' : '';

    return SectionCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: amountColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconForType(transaction.relatedType),
              color: amountColor,
              size: 22,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.title, style: AppTextStyles.bodyMedium),
                Text(transaction.subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$prefix Rs. ${transaction.amount.abs().toStringAsFixed(0)}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: amountColor,
                ),
              ),
              Text(
                _statusLabel(transaction.status),
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: _statusColor(transaction.status),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

IconData _iconFor(PaymentMethodType type) {
  return switch (type) {
    PaymentMethodType.visa || PaymentMethodType.mastercard => Iconsax.card,
    PaymentMethodType.jazzcash || PaymentMethodType.easypaisa => Iconsax.mobile,
    PaymentMethodType.bankTransfer => Iconsax.bank,
  };
}

String _titleFor(SavedPaymentMethod method) {
  return switch (method.type) {
    PaymentMethodType.visa => 'Visa',
    PaymentMethodType.mastercard => 'Mastercard',
    PaymentMethodType.jazzcash => 'JazzCash',
    PaymentMethodType.easypaisa => 'EasyPaisa',
    PaymentMethodType.bankTransfer => 'Bank Account',
  };
}

IconData _iconForType(WalletTransactionRelatedType type) {
  return switch (type) {
    WalletTransactionRelatedType.consultation => Iconsax.video,
    WalletTransactionRelatedType.labTest => Iconsax.health,
    WalletTransactionRelatedType.medicineOrder => Iconsax.box,
    WalletTransactionRelatedType.topUp => Iconsax.wallet_add,
    WalletTransactionRelatedType.refund => Iconsax.arrow_left_2,
  };
}

String _statusLabel(WalletTransactionStatus status) {
  return switch (status) {
    WalletTransactionStatus.completed => 'Completed',
    WalletTransactionStatus.pending => 'Pending',
    WalletTransactionStatus.failed => 'Failed',
  };
}

Color _statusColor(WalletTransactionStatus status) {
  return switch (status) {
    WalletTransactionStatus.completed => AppColors.green,
    WalletTransactionStatus.pending => AppColors.warning,
    WalletTransactionStatus.failed => AppColors.danger,
  };
}
