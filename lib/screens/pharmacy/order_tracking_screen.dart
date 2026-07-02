import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/pharmacy_order.dart';
import '../../repositories/pharmacy_orders_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/common/section_card.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({
    super.key,
    required this.order,
    required this.ordersRepository,
  });

  final PharmacyOrder order;
  final PharmacyOrdersRepository ordersRepository;

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late PharmacyOrder _order;

  static const _steps = [
    PharmacyOrderStatus.pending,
    PharmacyOrderStatus.accepted,
    PharmacyOrderStatus.preparing,
    PharmacyOrderStatus.packed,
    PharmacyOrderStatus.outForDelivery,
    PharmacyOrderStatus.delivered,
  ];

  static const _stepLabels = [
    'Received',
    'Accepted',
    'Preparing',
    'Packed',
    'Out for Delivery',
    'Delivered',
  ];

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _simulateProgress();
  }

  Future<void> _simulateProgress() async {
    final currentIndex = _steps.indexOf(_order.status);
    if (currentIndex == -1 || _order.status == PharmacyOrderStatus.delivered) {
      return;
    }
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final nextIndex = (currentIndex + 1).clamp(0, _steps.length - 1);
    if (nextIndex == currentIndex) return;
    try {
      final updated = await widget.ordersRepository.updateOrderStatus(
        _order.id,
        _steps[nextIndex],
      );
      if (!mounted) return;
      setState(() => _order = updated);
      if (_order.status != PharmacyOrderStatus.delivered) {
        _simulateProgress();
      }
    } catch (_) {}
  }

  int get _activeIndex {
    if (_order.status == PharmacyOrderStatus.cancelled) return -1;
    return _steps.indexOf(_order.status).clamp(0, _steps.length - 1);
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
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
        ),
        title: Text('Order Tracking', style: AppTextStyles.screenTitle),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order #${_order.id}', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 4),
                Text(
                  'Total: Rs. ${_order.totalAmount.toStringAsFixed(0)}',
                  style: AppTextStyles.body,
                ),
                if (_order.deliveryFee == 0)
                  Text(
                    'Free delivery applied',
                    style: AppTextStyles.caption.copyWith(color: AppColors.green),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          Text('Order Status', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.lg),
          ...List.generate(_steps.length, (index) {
            final isComplete = index <= _activeIndex;
            final isActive = index == _activeIndex;
            return _TrackingStep(
              label: _stepLabels[index],
              isComplete: isComplete,
              isActive: isActive,
              isLast: index == _steps.length - 1,
            );
          }),
          if (_order.status == PharmacyOrderStatus.delivered) ...[
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Icon(Iconsax.tick_circle, color: AppColors.green, size: 48),
            ),
            const SizedBox(height: AppSpacing.sm),
            Center(
              child: Text(
                'Order delivered successfully!',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  color: AppColors.green,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrackingStep extends StatelessWidget {
  const _TrackingStep({
    required this.label,
    required this.isComplete,
    required this.isActive,
    required this.isLast,
  });

  final String label;
  final bool isComplete;
  final bool isActive;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = isComplete ? AppColors.green : AppColors.lightBlue;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isComplete ? AppColors.green : AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive ? AppColors.primary : color,
                  width: isActive ? 2 : 1,
                ),
              ),
              child: isComplete
                  ? const Icon(Icons.check, size: 14, color: AppColors.white)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 36,
                color: isComplete ? AppColors.green : AppColors.lightBlue,
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isActive ? AppColors.primary : AppColors.dark,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
