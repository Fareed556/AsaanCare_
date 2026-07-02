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

class BloodSugarTrackerScreen extends StatefulWidget {
  const BloodSugarTrackerScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<BloodSugarTrackerScreen> createState() =>
      _BloodSugarTrackerScreenState();
}

class _BloodSugarTrackerScreenState extends State<BloodSugarTrackerScreen> {
  final _valueController = TextEditingController();
  BloodSugarReadingType _type = BloodSugarReadingType.fasting;
  List<BloodSugarEntry> _history = [];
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
    _valueController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final history = await widget.repository.getBloodSugarHistory();
      if (!mounted) return;
      setState(() {
        _history = history;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "Couldn't load blood sugar readings";
      });
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final value = int.tryParse(_valueController.text.trim());
    if (value == null || value <= 0) {
      AppSnackBar.error(context, 'Enter a valid blood sugar value');
      return;
    }
    final now = DateTime.now();
    setState(() => _isSaving = true);
    try {
      await widget.repository.addBloodSugarEntry(
        value: value,
        readingType: _type,
        date: now,
        time: TimeOfDay.fromDateTime(now),
      );
      _valueController.clear();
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
      await widget.repository.deleteBloodSugarEntry(id);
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
      title: 'Blood Sugar Tracker',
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _valueController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Value (mg/dL)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Reading type', style: AppTextStyles.label),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<BloodSugarReadingType>(
                    segments: const [
                      ButtonSegment(
                        value: BloodSugarReadingType.fasting,
                        label: Text('Fasting'),
                      ),
                      ButtonSegment(
                        value: BloodSugarReadingType.postMeal,
                        label: Text('Post-meal'),
                      ),
                      ButtonSegment(
                        value: BloodSugarReadingType.random,
                        label: Text('Random'),
                      ),
                    ],
                    selected: {_type},
                    onSelectionChanged: (s) =>
                        setState(() => _type = s.first),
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
              const HealthEmptyState(message: 'No blood sugar readings yet')
            else
              ..._history.map(
                (e) => HealthHistoryTile(
                  title: '${e.value} mg/dL',
                  subtitle:
                      '${e.readingType.name} · ${HealthReadingUtils.bloodSugarLabel(e.value, e.readingType)}',
                  accent: HealthReadingUtils.bloodSugarColor(
                    e.value,
                    e.readingType,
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
