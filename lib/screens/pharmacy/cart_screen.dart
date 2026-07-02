import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/medicine.dart';
import '../../repositories/cart_repository.dart';
import '../../repositories/local_cart_repository.dart';
import '../../repositories/local_medicines_repository.dart';
import '../../repositories/medicines_repository.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/section_card.dart';

class CartScreen extends StatefulWidget {
  CartScreen({
    super.key,
    MedicinesRepository? medicinesRepository,
    CartRepository? cartRepository,
  })  : _medicinesRepository =
            medicinesRepository ?? LocalMedicinesRepository(),
        _cartRepository = cartRepository ??
            LocalCartRepository(
              medicinesRepository:
                  medicinesRepository ?? LocalMedicinesRepository(),
            );

  final MedicinesRepository _medicinesRepository;
  final CartRepository _cartRepository;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartLine {
  const _CartLine({required this.medicine, required this.quantity});

  final Medicine medicine;
  final int quantity;

  double get lineTotal => medicine.price * quantity;
}

class _CartScreenState extends State<CartScreen> {
  List<_CartLine> _lines = [];
  double _subtotal = 0;
  bool _loading = true;

  static const _deliveryFeeAmount = 99.0;
  static const _freeDeliveryThreshold = 499.0;

  double get _deliveryFee =>
      _subtotal >= _freeDeliveryThreshold ? 0 : _deliveryFeeAmount;

  double get _total => _subtotal + _deliveryFee;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    setState(() => _loading = true);
    final items = await widget._cartRepository.getCartItems();
    final lines = <_CartLine>[];
    for (final item in items) {
      final medicine =
          await widget._medicinesRepository.getMedicineById(item.medicineId);
      if (medicine != null) {
        lines.add(_CartLine(medicine: medicine, quantity: item.quantity));
      }
    }
    final subtotal = await widget._cartRepository.getCartTotal();
    if (!mounted) return;
    setState(() {
      _lines = lines;
      _subtotal = subtotal;
      _loading = false;
    });
  }

  Future<void> _updateQuantity(String medicineId, int qty) async {
    await widget._cartRepository.updateQuantity(medicineId, qty);
    await _loadCart();
  }

  Future<void> _removeItem(String medicineId) async {
    await widget._cartRepository.removeFromCart(medicineId);
    await _loadCart();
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
        title: Text('Cart', style: AppTextStyles.screenTitle),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _lines.isEmpty
              ? Center(
                  child: Text(
                    'Your cart is empty',
                    style: AppTextStyles.body.copyWith(color: AppColors.grey),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                        itemCount: _lines.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final line = _lines[index];
                          return _CartItemCard(
                            line: line,
                            onRemove: () => _removeItem(line.medicine.id),
                            onQuantityChanged: (qty) =>
                                _updateQuantity(line.medicine.id, qty),
                          );
                        },
                      ),
                    ),
                    SectionCard(
                      margin: const EdgeInsets.all(AppSpacing.screenHorizontal),
                      child: Column(
                        children: [
                          _SummaryRow(
                            label: 'Subtotal',
                            value: 'Rs. ${_subtotal.toStringAsFixed(0)}',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _SummaryRow(
                            label: 'Delivery Fee',
                            value: _deliveryFee == 0
                                ? 'FREE'
                                : 'Rs. ${_deliveryFee.toStringAsFixed(0)}',
                            valueColor: _deliveryFee == 0
                                ? AppColors.green
                                : AppColors.dark,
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
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                        child: PrimaryButton(
                          label: 'Checkout',
                          onPressed: () async {
                            await Navigator.pushNamed(
                              context,
                              AppRoutes.checkout,
                            );
                            await _loadCart();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.line,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  final _CartLine line;
  final VoidCallback onRemove;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: AppNetworkImage(
              imageUrl: line.medicine.imageUrl,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.medicine.name, style: AppTextStyles.bodyMedium),
                Text(
                  'Rs. ${line.medicine.price.toStringAsFixed(0)}',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    _QtyButton(
                      icon: Icons.remove,
                      onTap: line.quantity > 1
                          ? () => onQuantityChanged(line.quantity - 1)
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${line.quantity}',
                        style: AppTextStyles.label,
                      ),
                    ),
                    _QtyButton(
                      icon: Icons.add,
                      onTap: () => onQuantityChanged(line.quantity + 1),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onRemove,
                      icon: const Icon(Iconsax.trash, color: AppColors.danger),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightBlue),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: AppColors.dark),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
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
        Text(
          value,
          style: style.copyWith(color: valueColor ?? AppColors.dark),
        ),
      ],
    );
  }
}
