import 'package:file_picker/file_picker.dart';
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
import '../../utils/page_transitions.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/filter_chip_bar.dart';
import '../../widgets/common/scale_tap.dart';
import '../../widgets/common/section_card.dart';
import 'medicine_detail_screen.dart';

class PharmacyScreen extends StatefulWidget {
  PharmacyScreen({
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
  State<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends State<PharmacyScreen> {
  static const _categories = [
    'All',
    'Medicines',
    'Vitamins',
    'Health Care',
    'Baby Care',
  ];

  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';
  List<Medicine> _medicines = [];
  int _cartCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final medicines = await widget._medicinesRepository.getAllMedicines();
    final cart = await widget._cartRepository.getCartItems();
    if (!mounted) return;
    setState(() {
      _medicines = medicines;
      _cartCount = cart.fold<int>(0, (sum, item) => sum + item.quantity);
      _loading = false;
    });
  }

  Future<void> _refreshCartCount() async {
    final cart = await widget._cartRepository.getCartItems();
    if (!mounted) return;
    setState(() {
      _cartCount = cart.fold<int>(0, (sum, item) => sum + item.quantity);
    });
  }

  List<Medicine> get _filteredMedicines {
    final query = _searchQuery.trim().toLowerCase();
    return _medicines.where((medicine) {
      if (!_matchesCategory(medicine, _selectedCategory)) return false;
      if (query.isEmpty) return true;
      return medicine.name.toLowerCase().contains(query) ||
          medicine.genericName.toLowerCase().contains(query) ||
          medicine.brand.toLowerCase().contains(query);
    }).toList();
  }

  bool _matchesCategory(Medicine medicine, String chip) {
    switch (chip) {
      case 'Medicines':
        return medicine.category == MedicineCategory.painRelief ||
            medicine.category == MedicineCategory.diabetes ||
            medicine.category == MedicineCategory.heart ||
            medicine.category == MedicineCategory.bloodPressure;
      case 'Vitamins':
        return medicine.category == MedicineCategory.vitamins;
      case 'Health Care':
        return medicine.category == MedicineCategory.personalCare ||
            medicine.category == MedicineCategory.firstAid ||
            medicine.category == MedicineCategory.medicalDevices;
      case 'Baby Care':
        return medicine.category == MedicineCategory.babyCare;
      default:
        return true;
    }
  }

  Future<void> _addToCart(Medicine medicine) async {
    await widget._cartRepository.addToCart(medicine.id, 1);
    await _refreshCartCount();
    if (!mounted) return;
    AppSnackBar.success(context, '${medicine.name} added to cart');
  }

  Future<void> _openMedicineDetail(Medicine medicine) async {
    await Navigator.push(
      context,
      PageTransitions.smooth(
        MedicineDetailScreen(
          medicine: medicine,
          cartRepository: widget._cartRepository,
        ),
        RouteSettings(
          name: AppRoutes.medicineDetail,
          arguments: medicine,
        ),
      ),
    );
    await _refreshCartCount();
  }

  Future<void> _openCart() async {
    await Navigator.pushNamed(context, AppRoutes.cart);
    await _refreshCartCount();
  }

  Future<void> _uploadPrescription() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'png', 'jpeg'],
    );
    if (!mounted) return;
    if (result != null && result.files.isNotEmpty) {
      AppSnackBar.success(
        context,
        'Prescription uploaded, pharmacist will review',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final popular = _filteredMedicines.take(6).toList();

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
        title: Text('Pharmacy & Medicines', style: AppTextStyles.screenTitle),
        centerTitle: true,
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: _openCart,
                icon: const Icon(Iconsax.shopping_cart, color: AppColors.dark),
              ),
              if (_cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.green,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Text(
                      '$_cartCount',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.primary,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xxl,
                ),
                children: [
                  StaggeredEntrance(
                    index: 0,
                    child: Row(
                      children: [
                        Expanded(
                          child: AppSearchBar(
                            controller: _searchController,
                            hintText: 'Search medicine or health products...',
                            showClearButton: true,
                            onDebouncedChanged: (value) =>
                                setState(() => _searchQuery = value),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ScaleTap(
                          onTap: () {
                            AppSnackBar.show(
                              context,
                              message: 'Voice search coming soon',
                            );
                          },
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                              border: Border.all(color: AppColors.lightBlue),
                            ),
                            child: const Icon(
                              Iconsax.microphone,
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  StaggeredEntrance(
                    index: 1,
                    child: FilterChipBar(
                      chips: _categories,
                      selected: _selectedCategory,
                      padding: EdgeInsets.zero,
                      onSelected: (chip) =>
                          setState(() => _selectedCategory = chip),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  StaggeredEntrance(
                    index: 2,
                    child: _PromoBanner(onOrderNow: _openCart),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  StaggeredEntrance(
                    index: 3,
                    child: Text('Quick Order', style: AppTextStyles.sectionTitle),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  StaggeredEntrance(
                    index: 4,
                    child: Row(
                      children: [
                        Expanded(
                          child: _QuickOrderCard(
                            icon: Iconsax.document_upload,
                            iconColor: AppColors.green,
                            title: 'Upload Prescription',
                            subtitle: 'We will add medicines',
                            onTap: _uploadPrescription,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _QuickOrderCard(
                            icon: Iconsax.scan_barcode,
                            iconColor: AppColors.primary,
                            title: 'Scan QR Code',
                            subtitle: 'Upload from camera',
                            onTap: () {
                              AppSnackBar.show(
                                context,
                                message: 'QR scan coming soon',
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),
                  StaggeredEntrance(
                    index: 5,
                    child: Text('Popular Medicines', style: AppTextStyles.sectionTitle),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (popular.isEmpty)
                    Text(
                      'No medicines found',
                      style: AppTextStyles.caption,
                    )
                  else
                    ...List.generate(popular.length, (index) {
                      final medicine = popular[index];
                      return StaggeredEntrance(
                        index: 6 + index,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: _MedicineListTile(
                            medicine: medicine,
                            onTap: () => _openMedicineDetail(medicine),
                            onAdd: () => _addToCart(medicine),
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: AppSpacing.lg),
                  StaggeredEntrance(
                    index: 12,
                    child: _FreeDeliveryBanner(),
                  ),
                ],
              ),
            ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.onOrderNow});

  final VoidCallback onOrderNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        gradient: const LinearGradient(
          colors: [AppColors.lightBlue, Color(0xFFE8E0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flat 15% OFF\nOn all medicines',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.dark,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Use code: MEDICARE15',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ScaleTap(
                  onTap: onOrderNow,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Order Now',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Iconsax.health, size: 56, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _QuickOrderCard extends StatelessWidget {
  const _QuickOrderCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScaleTap(
      onTap: onTap,
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: AppSpacing.sm),
            Text(title, style: AppTextStyles.label),
            const SizedBox(height: 4),
            Text(subtitle, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}

class _MedicineListTile extends StatelessWidget {
  const _MedicineListTile({
    required this.medicine,
    required this.onTap,
    required this.onAdd,
  });

  final Medicine medicine;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return ScaleTap(
      onTap: onTap,
      child: SectionCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              child: AppNetworkImage(
                imageUrl: medicine.imageUrl,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(medicine.name, style: AppTextStyles.bodyMedium),
                  Text(
                    medicine.genericName,
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Rs. ${medicine.price.toStringAsFixed(0)}',
                    style: AppTextStyles.label.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            ScaleTap(
              onTap: onAdd,
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: AppColors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FreeDeliveryBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.truck_fast, color: AppColors.white, size: 32),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Free Delivery on orders above Rs.499',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                color: AppColors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
