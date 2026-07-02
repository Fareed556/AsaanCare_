import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../data/dummy_medicines.dart';
import '../../models/medicine.dart';
import '../../models/prescription.dart';
import '../../repositories/cart_repository.dart';
import '../../repositories/local_cart_repository.dart';
import '../../repositories/local_medicines_repository.dart';
import '../../repositories/medicines_repository.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_feedback.dart';
import '../../utils/date_time_format.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_network_image.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/doctor_avatar.dart';
import '../../widgets/common/section_card.dart';

class PrescriptionDetailScreen extends StatefulWidget {
  PrescriptionDetailScreen({
    super.key,
    required this.prescription,
    MedicinesRepository? medicinesRepository,
    CartRepository? cartRepository,
  })  : _medicinesRepository =
            medicinesRepository ?? LocalMedicinesRepository(),
        _cartRepository = cartRepository ??
            LocalCartRepository(
              medicinesRepository:
                  medicinesRepository ?? LocalMedicinesRepository(),
            );

  final Prescription prescription;
  final MedicinesRepository _medicinesRepository;
  final CartRepository _cartRepository;

  @override
  State<PrescriptionDetailScreen> createState() =>
      _PrescriptionDetailScreenState();
}

class _PrescriptionDetailScreenState extends State<PrescriptionDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _buying = false;

  Prescription get _rx => widget.prescription;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _avatarUrl(String name) =>
      'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=EAF6FF&color=2563FF&size=200';

  Medicine? _matchMedicine(
    PrescriptionMedicine rxMed,
    List<Medicine> catalog,
  ) {
    final byName = MedicinesData.findByName(rxMed.name);
    if (byName != null) return byName;

    final byGeneric = MedicinesData.findByName(rxMed.genericName);
    if (byGeneric != null) return byGeneric;

    for (final medicine in catalog) {
      if (medicine.name.toLowerCase() == rxMed.name.toLowerCase()) {
        return medicine;
      }
    }
    for (final medicine in catalog) {
      if (medicine.genericName.toLowerCase() ==
          rxMed.genericName.toLowerCase()) {
        return medicine;
      }
    }
    return null;
  }

  Future<void> _buyAllMedicines({bool navigateToCart = false}) async {
    if (_buying) return;
    setState(() => _buying = true);
    try {
      final catalog = await widget._medicinesRepository.getAllMedicines();
      var added = 0;
      var skipped = 0;

      for (final rxMed in _rx.medicines) {
        final medicine = _matchMedicine(rxMed, catalog);
        if (medicine == null) {
          skipped++;
          continue;
        }
        await widget._cartRepository.addToCart(medicine.id, 1);
        added++;
      }

      if (!mounted) return;

      if (added == 0) {
        AppSnackBar.error(
          context,
          'No matching medicines found in pharmacy catalog',
        );
        return;
      }

      final message = skipped > 0
          ? '$added medicine(s) added to cart ($skipped not found in catalog)'
          : '$added medicine(s) added to cart';
      AppSnackBar.success(context, message);

      if (navigateToCart) {
        await Navigator.pushNamed(context, AppRoutes.cart);
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, "Couldn't add medicines to cart");
      }
    } finally {
      if (mounted) setState(() => _buying = false);
    }
  }

  String _foodTimingLabel(PrescriptionFoodTiming timing) {
    return switch (timing) {
      PrescriptionFoodTiming.beforeFood => 'Before Food',
      PrescriptionFoodTiming.afterFood => 'After Food',
    };
  }

  String _timingSummary(PrescriptionMedicine med) {
    final parts = <String>[];
    if (med.morningCount > 0) {
      parts.add('Morning - ${med.morningCount}');
    }
    if (med.afternoonCount > 0) {
      parts.add('Afternoon - ${med.afternoonCount}');
    }
    if (med.nightCount > 0) {
      parts.add('Night - ${med.nightCount}');
    }
    return parts.join(' | ');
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
        title: Text('Prescription Details', style: AppTextStyles.screenTitle),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: NestedScrollView(
              headerSliverBuilder: (context, _) => [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      AppSpacing.sm,
                      AppSpacing.screenHorizontal,
                      AppSpacing.md,
                    ),
                    child: _HeaderCard(
                      prescription: _rx,
                      patientAvatarUrl: _avatarUrl(_rx.patientName),
                      doctorAvatarUrl: _avatarUrl(_rx.doctorName),
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _TabBarDelegate(
                    TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: AppColors.grey,
                      indicatorColor: AppColors.primary,
                      labelStyle: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: GoogleFonts.poppins(fontSize: 13),
                      tabAlignment: TabAlignment.start,
                      tabs: [
                        const Tab(text: 'Prescription'),
                        Tab(text: 'Medicines (${_rx.medicines.length})'),
                        Tab(text: 'Tests (${_rx.tests.length})'),
                        const Tab(text: 'Advice'),
                        const Tab(text: 'Follow-up'),
                      ],
                    ),
                  ),
                ),
              ],
              body: TabBarView(
                controller: _tabController,
                children: [
                  _PrescriptionTab(prescription: _rx),
                  _MedicinesTab(
                    prescription: _rx,
                    foodTimingLabel: _foodTimingLabel,
                    timingSummary: _timingSummary,
                    onBuyAll: () => _buyAllMedicines(),
                    buying: _buying,
                  ),
                  _TestsTab(prescription: _rx),
                  _AdviceTab(prescription: _rx),
                  _FollowUpTab(prescription: _rx),
                ],
              ),
            ),
          ),
          _BottomActions(
            buying: _buying,
            onOrder: () => _buyAllMedicines(navigateToCart: true),
            onDownload: () => showComingSoonSnackBar(
              context,
              feature: 'Download PDF',
            ),
            onShare: () => showComingSoonSnackBar(context, feature: 'Share'),
            onPrint: () => showComingSoonSnackBar(context, feature: 'Print'),
          ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.prescription,
    required this.patientAvatarUrl,
    required this.doctorAvatarUrl,
  });

  final Prescription prescription;
  final String patientAvatarUrl;
  final String doctorAvatarUrl;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DoctorAvatar(
                imageUrl: patientAvatarUrl,
                size: 48,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prescription.patientName,
                      style: AppTextStyles.bodyMedium,
                    ),
                    Text(
                      '${prescription.patientAge} Years • ${prescription.patientGender}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Iconsax.calendar,
                        size: 14,
                        color: AppColors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatDateShort(prescription.prescriptionDate),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'PMDC # ${prescription.doctorPmdcNumber}',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DoctorAvatar(
                imageUrl: doctorAvatarUrl,
                size: 48,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            prescription.doctorName,
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                        if (prescription.doctorIsVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Iconsax.verify5,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      prescription.doctorQualification,
                      style: AppTextStyles.caption,
                    ),
                    Text(
                      prescription.doctorSpecialty,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrescriptionTab extends StatelessWidget {
  const _PrescriptionTab({required this.prescription});

  final Prescription prescription;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: [
        _SectionHeader(
          icon: Iconsax.document_text,
          color: AppColors.purple,
          title: 'Diagnosis',
        ),
        const SizedBox(height: AppSpacing.sm),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LabelValue(
                label: 'Primary Diagnosis',
                value: prescription.diagnosis,
              ),
              const SizedBox(height: AppSpacing.md),
              _LabelValue(
                label: 'Symptoms',
                value: prescription.symptoms,
              ),
              const SizedBox(height: AppSpacing.md),
              _LabelValue(label: 'Notes', value: prescription.notes),
            ],
          ),
        ),
      ],
    );
  }
}

class _MedicinesTab extends StatelessWidget {
  const _MedicinesTab({
    required this.prescription,
    required this.foodTimingLabel,
    required this.timingSummary,
    required this.onBuyAll,
    required this.buying,
  });

  final Prescription prescription;
  final String Function(PrescriptionFoodTiming) foodTimingLabel;
  final String Function(PrescriptionMedicine) timingSummary;
  final VoidCallback onBuyAll;
  final bool buying;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: _SectionHeader(
                icon: Iconsax.health,
                color: AppColors.purple,
                title: 'Medicines (${prescription.medicines.length})',
              ),
            ),
            TextButton(
              onPressed: buying ? null : onBuyAll,
              child: Text(
                'Buy All Medicines',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ...prescription.medicines.map(
          (med) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: SectionCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: AppNetworkImage(
                      imageUrl: med.imageUrl,
                      width: 56,
                      height: 56,
                      fallbackIcon: Iconsax.health,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(med.name, style: AppTextStyles.bodyMedium),
                        Text(med.genericName, style: AppTextStyles.caption),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: [
                            _InfoChip(label: med.dosage),
                            _InfoChip(label: med.frequency),
                            _InfoChip(label: '${med.durationDays} Days'),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightBlue,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            foodTimingLabel(med.foodTiming),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          timingSummary(med),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TestsTab extends StatelessWidget {
  const _TestsTab({required this.prescription});

  final Prescription prescription;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: [
        _SectionHeader(
          icon: Iconsax.health,
          color: AppColors.green,
          title: 'Tests (${prescription.tests.length})',
        ),
        const SizedBox(height: AppSpacing.sm),
        SectionCard(
          child: Column(
            children: [
              for (var i = 0; i < prescription.tests.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                _TestRow(test: prescription.tests[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AdviceTab extends StatelessWidget {
  const _AdviceTab({required this.prescription});

  final Prescription prescription;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: [
        _SectionHeader(
          icon: Iconsax.user,
          color: AppColors.warning,
          title: 'Advice',
        ),
        const SizedBox(height: AppSpacing.sm),
        SectionCard(
          child: Column(
            children: [
              for (var i = 0; i < prescription.advice.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Iconsax.tick_circle5,
                      size: 18,
                      color: AppColors.green,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        prescription.advice[i],
                        style: AppTextStyles.body,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FollowUpTab extends StatelessWidget {
  const _FollowUpTab({required this.prescription});

  final Prescription prescription;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.md,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: [
        _SectionHeader(
          icon: Iconsax.calendar_add,
          color: AppColors.primary,
          title: 'Follow-up',
        ),
        const SizedBox(height: AppSpacing.sm),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Iconsax.calendar,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Next Visit: ${formatDateFull(prescription.followUpDate)}',
                    style: AppTextStyles.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'With ${prescription.followUpDoctorName}',
                style: AppTextStyles.caption,
              ),
              const Divider(height: AppSpacing.lg),
              Text(
                prescription.doctorName,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark,
                  fontStyle: FontStyle.italic,
                ),
              ),
              Text(
                prescription.doctorQualification,
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary, width: 1.5),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Column(
                  children: [
                    Text(
                      'AsaanCare',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'VERIFIED PRESCRIPTION',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'PMDC # ${prescription.doctorPmdcNumber}',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.buying,
    required this.onOrder,
    required this.onDownload,
    required this.onShare,
    required this.onPrint,
  });

  final bool buying;
  final VoidCallback onOrder;
  final VoidCallback onDownload;
  final VoidCallback onShare;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.md,
            AppSpacing.screenHorizontal,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                label: 'Order Medicines',
                icon: Iconsax.shopping_cart,
                isLoading: buying,
                onPressed: onOrder,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _OutlineAction(
                      icon: Iconsax.document_download,
                      label: 'Download PDF',
                      onTap: onDownload,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _OutlineAction(
                      icon: Iconsax.export_3,
                      label: 'Share',
                      onTap: onShare,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _OutlineAction(
                      icon: Iconsax.printer,
                      label: 'Print',
                      onTap: onPrint,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutlineAction extends StatelessWidget {
  const _OutlineAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.dark,
        side: const BorderSide(color: AppColors.lightBlue),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.color,
    required this.title,
  });

  final IconData icon;
  final Color color;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(title, style: AppTextStyles.sectionTitle),
      ],
    );
  }
}

class _LabelValue extends StatelessWidget {
  const _LabelValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 2),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.lightBlue),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.dark,
        ),
      ),
    );
  }
}

class _TestRow extends StatelessWidget {
  const _TestRow({required this.test});

  final PrescriptionTest test;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.lightBlue),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.document, size: 16, color: AppColors.green),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(test.name, style: AppTextStyles.body),
          ),
        ],
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: AppColors.background,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar;
}
