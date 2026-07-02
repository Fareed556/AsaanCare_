import 'package:flutter/material.dart';

import '../../models/health_data.dart';
import '../../repositories/health_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/section_card.dart';
import 'health_tool_widgets.dart';

class CalorieCalculatorScreen extends StatefulWidget {
  const CalorieCalculatorScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<CalorieCalculatorScreen> createState() =>
      _CalorieCalculatorScreenState();
}

class _CalorieCalculatorScreenState extends State<CalorieCalculatorScreen> {
  CalorieEntry? _today;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  final _mealNameController = TextEditingController();
  final _mealCaloriesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _mealNameController.dispose();
    _mealCaloriesController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final today = await widget.repository.getCaloriesForDate(DateTime.now());
      if (!mounted) return;
      setState(() {
        _today = today;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "Couldn't load calorie data";
      });
    }
  }

  Future<void> _addMeal() async {
    if (_isSaving) return;
    final name = _mealNameController.text.trim();
    final calories = int.tryParse(_mealCaloriesController.text.trim());
    if (name.isEmpty || calories == null || calories <= 0) {
      AppSnackBar.error(context, 'Enter a meal name and valid calories');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await widget.repository.addMeal(
        date: DateTime.now(),
        name: name,
        calories: calories,
      );
      _mealNameController.clear();
      _mealCaloriesController.clear();
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't add meal");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = _today;
    final progress = today == null || today.targetCalories == 0
        ? 0.0
        : today.consumedCalories / today.targetCalories;

    return HealthToolScaffold(
      title: 'Calorie Calculator',
      child: HealthStateView(
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRetry: _load,
        child: today == null
            ? const HealthEmptyState(message: 'No calorie data available')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Today's intake",
                            style: AppTextStyles.sectionTitle),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          '${today.consumedCalories} / ${today.targetCalories} kcal',
                          style: AppTextStyles.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            minHeight: 10,
                            backgroundColor: AppColors.lightBlue,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SectionCard(
                    child: Column(
                      children: [
                        TextField(
                          controller: _mealNameController,
                          decoration: const InputDecoration(
                            labelText: 'Meal name',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _mealCaloriesController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Calories',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        PrimaryButton(
                          label: 'Add Meal',
                          onPressed: _addMeal,
                          isLoading: _isSaving,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Logged meals', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: AppSpacing.md),
                  if (today.meals.isEmpty)
                    const HealthEmptyState(message: 'No meals logged today')
                  else
                    ...today.meals.reversed.map(
                      (m) => HealthHistoryTile(
                        title: m.name,
                        subtitle:
                            '${m.calories} kcal · ${m.time.hour}:${m.time.minute.toString().padLeft(2, '0')}',
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
