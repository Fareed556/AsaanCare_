import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/prescription.dart';
import '../../repositories/local_prescriptions_repository.dart';
import '../../repositories/prescriptions_repository.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/date_time_format.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/doctor_avatar.dart';
import '../../widgets/common/scale_tap.dart';
import '../../widgets/common/section_card.dart';

class PrescriptionsListScreen extends StatefulWidget {
  PrescriptionsListScreen({super.key, PrescriptionsRepository? repository})
      : _repository = repository ?? LocalPrescriptionsRepository();

  final PrescriptionsRepository _repository;

  @override
  State<PrescriptionsListScreen> createState() =>
      _PrescriptionsListScreenState();
}

class _PrescriptionsListScreenState extends State<PrescriptionsListScreen> {
  List<Prescription> _prescriptions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await widget._repository.getPrescriptions();
      if (!mounted) return;
      setState(() {
        _prescriptions = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      AppSnackBar.error(context, "Couldn't load prescriptions");
    }
  }

  void _openDetail(Prescription prescription) {
    Navigator.pushNamed(
      context,
      AppRoutes.prescriptionDetail,
      arguments: prescription,
    );
  }

  String _avatarUrl(String name) =>
      'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=EAF6FF&color=2563FF&size=200';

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
        title: Text('My Prescriptions', style: AppTextStyles.screenTitle),
        centerTitle: true,
      ),
      body: _loading
          ? Center(child: AppLoading.indicator())
          : _prescriptions.isEmpty
              ? Center(
                  child: Text(
                    'No prescriptions yet',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.grey,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  color: AppColors.primary,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      AppSpacing.sm,
                      AppSpacing.screenHorizontal,
                      AppSpacing.xxl,
                    ),
                    itemCount: _prescriptions.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final rx = _prescriptions[index];
                      return StaggeredEntrance(
                        index: index,
                        child: ScaleTap(
                          onTap: () => _openDetail(rx),
                          child: SectionCard(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DoctorAvatar(
                                  imageUrl: _avatarUrl(rx.doctorName),
                                  size: 52,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              rx.doctorName,
                                              style: AppTextStyles.bodyMedium,
                                            ),
                                          ),
                                          if (rx.doctorIsVerified)
                                            const Icon(
                                              Iconsax.verify5,
                                              size: 16,
                                              color: AppColors.primary,
                                            ),
                                        ],
                                      ),
                                      Text(
                                        rx.doctorSpecialty,
                                        style: AppTextStyles.caption,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.sm + 2,
                                          vertical: AppSpacing.xs,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.lightBlue,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          rx.diagnosis,
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Row(
                                        children: [
                                          const Icon(
                                            Iconsax.calendar,
                                            size: 14,
                                            color: AppColors.grey,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            formatDateShort(
                                              rx.prescriptionDate,
                                            ),
                                            style: AppTextStyles.caption,
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${rx.medicines.length} medicines',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.dark,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Iconsax.arrow_right_3,
                                            size: 16,
                                            color: AppColors.grey,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
