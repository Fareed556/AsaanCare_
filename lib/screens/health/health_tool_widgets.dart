import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/health_data.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/health_reading_utils.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_dialog.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/section_card.dart';

class HealthToolScaffold extends StatelessWidget {
  const HealthToolScaffold({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(title, style: AppTextStyles.screenTitle),
        centerTitle: true,
        actions: trailing != null ? [trailing!] : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        child: child,
      ),
    );
  }
}

class HealthDisclaimer extends StatelessWidget {
  const HealthDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Iconsax.info_circle, size: 16, color: AppColors.grey),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              kMedicalDisclaimer,
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ),
    );
  }
}

class HealthStateView extends StatelessWidget {
  const HealthStateView({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.child,
  });

  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return AppLoading.fullScreen();

    final message = errorMessage;
    if (message != null) {
      return HealthErrorState(message: message, onRetry: onRetry);
    }

    return child;
  }
}

class HealthErrorState extends StatelessWidget {
  const HealthErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: SectionCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Iconsax.warning_2,
                color: AppColors.danger,
                size: 34,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                message,
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(label: 'Retry', onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}

class HealthEmptyState extends StatelessWidget {
  const HealthEmptyState({
    super.key,
    required this.message,
    this.icon = Iconsax.document,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Icon(icon, color: AppColors.grey, size: 28),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class HealthHistoryTile extends StatelessWidget {
  const HealthHistoryTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.accent,
    this.onDelete,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final Color? accent;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          if (accent != null) ...[
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          ?trailing,
          if (onDelete != null)
            IconButton(
              icon: const Icon(Iconsax.trash, size: 18, color: AppColors.grey),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}

String activityLabel(ActivityType type) {
  switch (type) {
    case ActivityType.walk:
      return 'Walk';
    case ActivityType.yoga:
      return 'Yoga';
    case ActivityType.cycling:
      return 'Cycling';
    case ActivityType.stretching:
      return 'Stretching';
  }
}

IconData activityIcon(ActivityType type) {
  switch (type) {
    case ActivityType.walk:
      return Iconsax.routing;
    case ActivityType.yoga:
      return Iconsax.activity;
    case ActivityType.cycling:
      return Iconsax.driving;
    case ActivityType.stretching:
      return Iconsax.health;
  }
}

Future<int?> showMinutesDialog(BuildContext context, String label) async {
  final controller = TextEditingController();
  final result = await AppDialog.showCustom<int>(
    context,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('$label — minutes today', style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'e.g. 30'),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  final value = int.tryParse(controller.text.trim());
                  Navigator.pop(context, value);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  controller.dispose();
  return result;
}
