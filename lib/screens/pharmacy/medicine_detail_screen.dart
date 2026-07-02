import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/medicine.dart';
import '../../repositories/cart_repository.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/section_card.dart';

class MedicineDetailScreen extends StatefulWidget {
  const MedicineDetailScreen({
    super.key,
    required this.medicine,
    required this.cartRepository,
  });

  final Medicine medicine;
  final CartRepository cartRepository;

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  bool _isAdding = false;

  Future<void> _addToCart() async {
    if (_isAdding) return;

    if (widget.medicine.requiresPrescription) {
      final confirmed = await AppDialog.confirm(
        context,
        title: 'Prescription required',
        message:
            'This medicine requires a valid prescription. Do you have one uploaded or available?',
        confirmLabel: 'Yes, add to cart',
        cancelLabel: 'Cancel',
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _isAdding = true);
    try {
      await widget.cartRepository.addToCart(widget.medicine.id, 1);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.medicine.name} added to cart'),
          backgroundColor: AppColors.green,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final medicine = widget.medicine;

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
        title: Text('Medicine Details', style: AppTextStyles.screenTitle),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.cart),
            icon: const Icon(Iconsax.shopping_cart, color: AppColors.dark),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          100,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                child: AppNetworkImage(
                  imageUrl: medicine.imageUrl,
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(medicine.name, style: AppTextStyles.screenTitle),
            const SizedBox(height: 4),
            Text(
              '${medicine.brand} • ${medicine.genericName}',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Rs. ${medicine.price.toStringAsFixed(0)}',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            if (medicine.requiresPrescription) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Iconsax.info_circle, color: AppColors.warning),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Requires valid prescription',
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sectionGap),
            _DetailSection(title: 'Description', body: medicine.description),
            const SizedBox(height: AppSpacing.lg),
            _DetailSection(title: 'Dosage', body: medicine.dosageInfo),
            const SizedBox(height: AppSpacing.lg),
            _DetailSection(title: 'Side Effects', body: medicine.sideEffects),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: PrimaryButton(
            label: 'Add to Cart',
            isLoading: _isAdding,
            icon: Iconsax.shopping_cart,
            onPressed: _addToCart,
          ),
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(body, style: AppTextStyles.body),
        ],
      ),
    );
  }
}
