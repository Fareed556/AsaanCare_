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

class BloodPressureTrackerScreen extends StatefulWidget {
  const BloodPressureTrackerScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<BloodPressureTrackerScreen> createState() =>
      _BloodPressureTrackerScreenState();
}

class _BloodPressureTrackerScreenState extends State<BloodPressureTrackerScreen> {
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _pulseController = TextEditingController();
  List<BloodPressureEntry> _history = [];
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
    _systolicController.dispose();
    _diastolicController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final history = await widget.repository.getBloodPressureHistory();
      if (!mounted) return;
      setState(() {
        _history = history;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "Couldn't load blood pressure readings";
      });
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final systolic = int.tryParse(_systolicController.text.trim());
    final diastolic = int.tryParse(_diastolicController.text.trim());
    final pulse = int.tryParse(_pulseController.text.trim()) ?? 0;
    if (systolic == null ||
        systolic <= 0 ||
        diastolic == null ||
        diastolic <= 0) {
      AppSnackBar.error(context, 'Enter valid blood pressure values');
      return;
    }
    final now = DateTime.now();
    setState(() => _isSaving = true);
    try {
      await widget.repository.addBloodPressureEntry(
        systolic: systolic,
        diastolic: diastolic,
        pulse: pulse,
        date: now,
        time: TimeOfDay.fromDateTime(now),
      );
      _systolicController.clear();
      _diastolicController.clear();
      _pulseController.clear();
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't save reading");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteEntry(String id) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.repository.deleteBloodPressureEntry(id);
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't delete reading");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HealthToolScaffold(
      title: 'Blood Pressure Tracker',
      child: HealthStateView(
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRetry: _load,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HealthDisclaimer(),
            const SizedBox(height: AppSpacing.lg),
            SectionCard(
              child: Column(
                children: [
                  TextField(
                    controller: _systolicController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Systolic (mmHg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _diastolicController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Diastolic (mmHg)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _pulseController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Pulse (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Save Reading',
                    onPressed: _save,
                    isLoading: _isSaving,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('History', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            if (_history.isEmpty)
              const HealthEmptyState(message: 'No blood pressure readings yet')
            else
              ..._history.map(
                (e) => HealthHistoryTile(
                  title: '${e.systolic}/${e.diastolic} mmHg',
                  subtitle:
                      '${HealthReadingUtils.bloodPressureLabel(e.systolic, e.diastolic)} · Pulse ${e.pulse}',
                  accent: HealthReadingUtils.bloodPressureColor(
                    e.systolic,
                    e.diastolic,
                  ),
                  onDelete: () => _deleteEntry(e.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
