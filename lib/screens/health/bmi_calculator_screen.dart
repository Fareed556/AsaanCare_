import 'package:flutter/material.dart';

import '../../models/health_data.dart';
import '../../repositories/health_repository.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/health_reading_utils.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/section_card.dart';
import 'health_tool_widgets.dart';

class BmiCalculatorScreen extends StatefulWidget {
  const BmiCalculatorScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<BmiCalculatorScreen> createState() => _BmiCalculatorScreenState();
}

class _BmiCalculatorScreenState extends State<BmiCalculatorScreen> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  List<BmiEntry> _history = [];
  BmiEntry? _latest;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final history = await widget.repository.getBmiHistory();
      if (!mounted) return;
      setState(() {
        _history = history;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "Couldn't load BMI history";
      });
    }
  }

  Future<void> _calculate() async {
    if (_isSaving) return;
    final weight = double.tryParse(_weightController.text.trim());
    final height = double.tryParse(_heightController.text.trim());
    if (weight == null || weight <= 0 || height == null || height <= 0) {
      AppSnackBar.error(context, 'Enter valid weight and height');
      return;
    }
    setState(() => _isSaving = true);
    try {
      final entry = await widget.repository.addBmiEntry(
        weightKg: weight,
        heightCm: height,
      );
      if (!mounted) return;
      setState(() {
        _latest = entry;
        _history = [entry, ..._history];
      });
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't calculate BMI");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteEntry(String id) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.repository.deleteBmiEntry(id);
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't delete BMI entry");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _latest;
    return HealthToolScaffold(
      title: 'BMI Calculator',
      child: HealthStateView(
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRetry: _load,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your measurements', style: AppTextStyles.sectionTitle),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _weightController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _heightController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Height (cm)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Calculate',
                    onPressed: _calculate,
                    isLoading: _isSaving,
                  ),
                ],
              ),
            ),
            if (result != null) ...[
              const SizedBox(height: AppSpacing.lg),
              SectionCard(
                child: Column(
                  children: [
                    Text(
                      result.calculatedBmi.toStringAsFixed(1),
                      style: AppTextStyles.screenTitle.copyWith(
                        fontSize: 36,
                        color: HealthReadingUtils.bmiColor(result.category),
                      ),
                    ),
                    Text(
                      HealthReadingUtils.bmiLabel(result.category),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: HealthReadingUtils.bmiColor(result.category),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Text('History', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            if (_history.isEmpty)
              const HealthEmptyState(message: 'No BMI entries yet')
            else
              ..._history.map(
                (e) => HealthHistoryTile(
                  title: 'BMI ${e.calculatedBmi.toStringAsFixed(1)}',
                  subtitle:
                      '${HealthReadingUtils.bmiLabel(e.category)} · ${e.date.day}/${e.date.month}/${e.date.year}',
                  accent: HealthReadingUtils.bmiColor(e.category),
                  onDelete: () => _deleteEntry(e.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
