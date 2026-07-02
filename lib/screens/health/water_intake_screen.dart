import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/health_data.dart';
import '../../repositories/health_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/section_card.dart';
import 'health_tool_widgets.dart';

class WaterIntakeScreen extends StatefulWidget {
  const WaterIntakeScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<WaterIntakeScreen> createState() => _WaterIntakeScreenState();
}

class _WaterIntakeScreenState extends State<WaterIntakeScreen> {
  static const int _maxDailyGoal = 24;

  WaterEntry? _today;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  final _goalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final today = await widget.repository.getWaterForDate(DateTime.now());
      if (!mounted) return;
      _goalController.text = '${today.dailyGoalGlasses}';
      setState(() {
        _today = today;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "Couldn't load water intake";
      });
    }
  }

  Future<void> _addGlass() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.repository.addWaterGlass(DateTime.now());
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't add glass");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _saveGoal() async {
    if (_isSaving) return;
    final goal = int.tryParse(_goalController.text.trim());
    if (goal == null || goal < 1 || goal > _maxDailyGoal) {
      AppSnackBar.error(context, 'Goal must be between 1 and $_maxDailyGoal');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await widget.repository.setWaterGoal(goal);
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't update water goal");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = _today;
    return HealthToolScaffold(
      title: 'Water Intake',
      child: HealthStateView(
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRetry: _load,
        child: today == null
            ? const HealthEmptyState(message: 'No water data available')
            : Column(
                children: [
                  SectionCard(
                    child: Column(
                      children: [
                        Text(
                          '${today.glassesConsumed} / ${today.dailyGoalGlasses} glasses',
                          style: AppTextStyles.screenTitle,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children:
                              List.generate(today.dailyGoalGlasses, (index) {
                            final filled = index < today.glassesConsumed;
                            return Icon(
                              filled ? Iconsax.glass : Iconsax.glass_1,
                              size: 32,
                              color: filled
                                  ? AppColors.primary
                                  : AppColors.lightBlue,
                            );
                          }),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton.icon(
                          onPressed: _isSaving ? null : _addGlass,
                          icon: const Icon(Iconsax.add),
                          label: const Text('Add glass'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SectionCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _goalController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Daily goal (glasses)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        IconButton.filled(
                          onPressed: _isSaving ? null : _saveGoal,
                          icon: const Icon(Iconsax.tick_circle),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
