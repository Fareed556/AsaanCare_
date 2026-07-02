import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/wallet.dart';
import '../../repositories/cart_repository.dart';
import '../../repositories/local_cart_repository.dart';
import '../../repositories/local_medicines_repository.dart';
import '../../repositories/local_pharmacy_orders_repository.dart';
import '../../repositories/local_wallet_repository.dart';
import '../../repositories/pharmacy_orders_repository.dart';
import '../../repositories/wallet_repository.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/section_card.dart';
import 'order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  CheckoutScreen({
    super.key,
    CartRepository? cartRepository,
    WalletRepository? walletRepository,
    PharmacyOrdersRepository? ordersRepository,
  })  : _cartRepository = cartRepository ?? LocalCartRepository(
          medicinesRepository: LocalMedicinesRepository(),
        ),
        _walletRepository = walletRepository ?? LocalWalletRepository(),
        _ordersRepository = ordersRepository ??
            LocalPharmacyOrdersRepository(
              medicinesRepository: LocalMedicinesRepository(),
            );

  static const walletPaymentId = 'wallet';

  final CartRepository _cartRepository;
  final WalletRepository _walletRepository;
  final PharmacyOrdersRepository _ordersRepository;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<SavedPaymentMethod> _methods = [];
  double _subtotal = 0;
  double _balance = 0;
  String? _selectedPaymentId;
  bool _loading = true;
  bool _placing = false;

  static const _deliveryFeeAmount = 99.0;
  static const _freeDeliveryThreshold = 499.0;

  double get _deliveryFee =>
      _subtotal >= _freeDeliveryThreshold ? 0 : _deliveryFeeAmount;

  double get _total => _subtotal + _deliveryFee;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final methods = await widget._walletRepository.getSavedPaymentMethods();
    final subtotal = await widget._cartRepository.getCartTotal();
    final balance = await widget._walletRepository.getBalance();
    if (!mounted) return;
    setState(() {
      _methods = methods;
      _subtotal = subtotal;
      _balance = balance;
      _selectedPaymentId = methods.isEmpty
          ? CheckoutScreen.walletPaymentId
          : methods
              .firstWhere(
                (m) => m.isDefault,
                orElse: () => methods.first,
              )
              .id;
      _loading = false;
    });
  }

  Future<void> _placeOrder() async {
    if (_placing || _selectedPaymentId == null) return;
    final items = await widget._cartRepository.getCartItems();
    if (!mounted) return;
    if (items.isEmpty) {
      AppSnackBar.error(context, 'Your cart is empty');
      return;
    }

    setState(() => _placing = true);
    try {
      if (_selectedPaymentId == CheckoutScreen.walletPaymentId) {
        if (_balance < _total) {
          AppSnackBar.error(context, 'Insufficient wallet balance');
          return;
        }
        await widget._walletRepository.debit(
          _total,
          'Medicine Order',
          WalletTransactionRelatedType.medicineOrder,
        );
      }

      final order = await widget._ordersRepository.createOrder(
        items,
        _selectedPaymentId!,
      );
      await widget._cartRepository.clearCart();
      if (!mounted) return;

      await Navigator.pushReplacement(
        context,
        PageTransitions.smooth(
          OrderTrackingScreen(
            order: order,
            ordersRepository: widget._ordersRepository,
          ),
          RouteSettings(
            name: AppRoutes.orderTracking,
            arguments: order.id,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        AppSnackBar.error(context, 'Could not place order. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.dark,
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text('Checkout', style: AppTextStyles.screenTitle),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
                AppSpacing.screenHorizontal,
                100,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order Summary', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: AppSpacing.md),
                  SectionCard(
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: 'Subtotal',
                          value: 'Rs. ${_subtotal.toStringAsFixed(0)}',
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _SummaryRow(
                          label: 'Delivery',
                          value: _deliveryFee == 0
                              ? 'FREE'
                              : 'Rs. ${_deliveryFee.toStringAsFixed(0)}',
                        ),
                        const Divider(height: AppSpacing.lg),
                        _SummaryRow(
                          label: 'Total',
                          value: 'Rs. ${_total.toStringAsFixed(0)}',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  Text('Payment Method', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: AppSpacing.md),
                  _PaymentTile(
                    selected: _selectedPaymentId == CheckoutScreen.walletPaymentId,
                    icon: Iconsax.wallet_3,
                    label: 'Wallet Balance',
                    subtitle: 'Rs. ${_balance.toStringAsFixed(0)} available',
                    onTap: () => setState(
                      () => _selectedPaymentId = CheckoutScreen.walletPaymentId,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ..._methods.map(
                    (method) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _PaymentTile(
                        selected: _selectedPaymentId == method.id,
                        icon: _iconFor(method.type),
                        label: _labelFor(method),
                        subtitle: method.isDefault ? 'Default' : null,
                        onTap: () =>
                            setState(() => _selectedPaymentId = method.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: PrimaryButton(
            label: 'Place Order',
            isLoading: _placing,
            onPressed: _placeOrder,
          ),
        ),
      ),
    );
  }

  IconData _iconFor(PaymentMethodType type) {
    return switch (type) {
      PaymentMethodType.visa || PaymentMethodType.mastercard => Iconsax.card,
      PaymentMethodType.jazzcash || PaymentMethodType.easypaisa => Iconsax.mobile,
      PaymentMethodType.bankTransfer => Iconsax.bank,
    };
  }

  String _labelFor(SavedPaymentMethod method) {
    return switch (method.type) {
      PaymentMethodType.visa => 'Visa ${method.label}',
      PaymentMethodType.mastercard => 'Mastercard ${method.label}',
      PaymentMethodType.jazzcash => 'JazzCash ${method.label}',
      PaymentMethodType.easypaisa => 'EasyPaisa ${method.label}',
      PaymentMethodType.bankTransfer => 'Bank ${method.label}',
    };
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodyMedium),
                if (subtitle != null)
                  Text(subtitle!, style: AppTextStyles.caption),
              ],
            ),
          ),
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? AppColors.primary : AppColors.grey,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final style = isBold
        ? GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)
        : AppTextStyles.body;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
