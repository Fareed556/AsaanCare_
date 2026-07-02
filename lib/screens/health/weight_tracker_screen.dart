import 'package:flutter/material.dart';

import '../../models/health_data.dart';
import '../../repositories/health_repository.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/section_card.dart';
import 'health_tool_widgets.dart';

class WeightTrackerScreen extends StatefulWidget {
  const WeightTrackerScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<WeightTrackerScreen> createState() => _WeightTrackerScreenState();
}

class _WeightTrackerScreenState extends State<WeightTrackerScreen> {
  final _weightController = TextEditingController();
  List<WeightEntry> _history = [];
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
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final history = await widget.repository.getWeightHistory();
      if (!mounted) return;
      setState(() {
        _history = history;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "Couldn't load weight history";
      });
    }
  }

  Future<void> _logWeight() async {
    if (_isSaving) return;
    final weight = double.tryParse(_weightController.text.trim());
    if (weight == null || weight <= 0) {
      AppSnackBar.error(context, 'Enter a valid weight');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await widget.repository.addWeightEntry(weight, DateTime.now());
      _weightController.clear();
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't log weight");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteEntry(String id) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.repository.deleteWeightEntry(id);
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't delete weight entry");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return HealthToolScaffold(
      title: 'Weight Tracker',
      child: HealthStateView(
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRetry: _load,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionCard(
              child: Column(
                children: [
                  TextField(
                    controller: _weightController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: "Today's weight (kg)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Log Weight',
                    onPressed: _logWeight,
                    isLoading: _isSaving,
                  ),
                ],
              ),
            ),
            if (_history.length >= 2) ...[
              const SizedBox(height: AppSpacing.lg),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Trend', style: AppTextStyles.sectionTitle),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: 80,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final chartWidth = constraints.maxWidth.isFinite
                              ? constraints.maxWidth
                              : MediaQuery.sizeOf(context).width -
                                  AppSpacing.screenHorizontal * 2;
                          return CustomPaint(
                            size: Size(chartWidth, 80),
                            painter: _WeightTrendPainter(
                              weights: _history
                                  .take(7)
                                  .map((e) => e.weightKg)
                                  .toList()
                                  .reversed
                                  .toList(),
                            ),
                          );
                        },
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
              const HealthEmptyState(message: 'No weight logged yet')
            else
              ..._history.map(
                (e) => HealthHistoryTile(
                  title: '${e.weightKg.toStringAsFixed(1)} kg',
                  subtitle: '${e.date.day}/${e.date.month}/${e.date.year}',
                  onDelete: () => _deleteEntry(e.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Simple custom trend line (no fl_chart dependency).
class _WeightTrendPainter extends CustomPainter {
  _WeightTrendPainter({required this.weights});

  final List<double> weights;

  @override
  void paint(Canvas canvas, Size size) {
    if (weights.length < 2) return;
    final min = weights.reduce((a, b) => a < b ? a : b);
    final max = weights.reduce((a, b) => a > b ? a : b);
    final range = (max - min).clamp(0.5, double.infinity);
    final paint = Paint()
      ..color = const Color(0xFF2563FF)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (var i = 0; i < weights.length; i++) {
      final x = i / (weights.length - 1) * size.width;
      final y = size.height - ((weights[i] - min) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WeightTrendPainter oldDelegate) =>
      oldDelegate.weights != weights;
}
