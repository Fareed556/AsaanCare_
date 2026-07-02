import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../models/health_data.dart';
import '../../repositories/health_repository.dart';
import '../../repositories/local_records_repository.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/health_reading_utils.dart';
import '../../utils/page_transitions.dart';
import '../../widgets/animations/staggered_entrance.dart';
import '../../widgets/common/app_loading.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/section_card.dart';
import '../records/medical_records_screen.dart';
import 'blood_pressure_tracker_screen.dart';
import 'blood_sugar_tracker_screen.dart';
import 'bmi_calculator_screen.dart';
import 'calorie_calculator_screen.dart';
import 'health_tool_widgets.dart';
import 'medicine_reminder_screen.dart';
import 'water_intake_screen.dart';
import 'weight_tracker_screen.dart';

enum _HealthPeriod { today, week, month, year }

class HealthDashboardScreen extends StatefulWidget {
  const HealthDashboardScreen({
    super.key,
    required this.repository,
    this.showBackButton = false,
  });

  final HealthRepository repository;
  final bool showBackButton;

  @override
  State<HealthDashboardScreen> createState() => _HealthDashboardScreenState();
}

class _HealthDashboardScreenState extends State<HealthDashboardScreen> {
  _HealthPeriod _period = _HealthPeriod.today;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  int _healthScore = 0;
  List<ActivityEntry> _activities = [];
  List<MedicineReminder> _reminders = [];
  List<MedicineTakenLog> _takenToday = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      final today = DateTime.now();
      final results = await Future.wait([
        widget.repository.calculateHealthScore(today),
        widget.repository.getActivitiesForDate(today),
        widget.repository.getMedicineReminders(),
        widget.repository.getMedicineTakenLogsForDate(today),
      ]);
      if (!mounted) return;
      setState(() {
        _healthScore = results[0] as int;
        _activities = results[1] as List<ActivityEntry>;
        _reminders = (results[2] as List<MedicineReminder>)
            .where((r) => r.isActive)
            .toList();
        _takenToday = results[3] as List<MedicineTakenLog>;
        _isLoading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = "Couldn't load health data";
      });
    }
  }

  double get _scorePercent =>
      (_healthScore.clamp(0, 100) / 100).clamp(0.0, 1.0).toDouble();

  int _activityMinutes(ActivityType type) {
    return _activities
        .where((a) => a.type == type)
        .fold(0, (sum, a) => sum + a.durationMinutes);
  }

  Future<void> _editActivity(ActivityType type) async {
    if (_isSaving) return;
    final minutes = await showMinutesDialog(context, activityLabel(type));
    if (minutes == null) return;
    if (minutes < 0) {
      if (mounted) AppSnackBar.error(context, 'Minutes cannot be negative');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await widget.repository.setActivityDuration(
        type: type,
        date: DateTime.now(),
        durationMinutes: minutes,
      );
      await _load();
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, "Couldn't update activity");
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _takeMedicine(MedicineReminder reminder, int timeIndex) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.repository.toggleMedicineTaken(
        reminderId: reminder.id,
        date: DateTime.now(),
        timeIndex: timeIndex,
      );
      await _load();
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, "Couldn't update medicine status");
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _openTool(Widget screen, String routeName) {
    Navigator.push(
      context,
      PageTransitions.smooth(screen, RouteSettings(name: routeName)),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: widget.showBackButton,
        leading: widget.showBackButton
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                color: AppColors.dark,
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text('Health Dashboard', style: AppTextStyles.screenTitle),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Iconsax.calendar, color: AppColors.dark),
            onPressed: () {
              AppSnackBar.show(
                context,
                message: 'Health history calendar coming soon',
              );
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return AppLoading.fullScreen();
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        child: HealthErrorState(message: _error!, onRetry: _load),
      );
    }

    final isToday = _period == _HealthPeriod.today;

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          12,
          AppSpacing.screenHorizontal,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PeriodTabs(
              selected: _period,
              onChanged: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: 20),
            if (!isToday)
              SectionCard(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      'Trend view coming soon',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                ),
              )
            else ...[
              // Health Score Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    RepaintBoundary(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: _scorePercent),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return CircularPercentIndicator(
                            radius: 75,
                            lineWidth: 12,
                            percent: value,
                            animation: false,
                            circularStrokeCap: CircularStrokeCap.round,
                            progressColor: AppColors.primary,
                            backgroundColor: AppColors.lightBlue,
                            center: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$_healthScore',
                                  style: AppTextStyles.screenTitle.copyWith(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '/ 100',
                                  style: AppTextStyles.caption.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Health Score',
                      style: AppTextStyles.label.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      HealthReadingUtils.scoreMotivation(_healthScore),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Activities Section
              Text(
                'Activities',
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ActivityType.values.map((type) {
                    final minutes = _activityMinutes(type);
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () => _editActivity(type),
                        child: Container(
                          width: 90,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                activityIcon(type),
                                color: AppColors.primary,
                                size: 24,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                activityLabel(type),
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${minutes}m',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),
              // Medicine Reminders Section
              Text(
                'Medicine Reminders',
                style: AppTextStyles.sectionTitle.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _MedicineRemindersSection(
                reminders: _reminders,
                takenToday: _takenToday,
                onTake: _takeMedicine,
              ),
            ],
            const SizedBox(height: 24),
            // Health Tools Section
            Text(
              'Health Tools',
              style: AppTextStyles.sectionTitle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _ToolGrid(
              onOpen: _openTool,
              repository: widget.repository,
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicineRemindersSection extends StatelessWidget {
  const _MedicineRemindersSection({
    required this.reminders,
    required this.takenToday,
    required this.onTake,
  });

  final List<MedicineReminder> reminders;
  final List<MedicineTakenLog> takenToday;
  final Future<void> Function(MedicineReminder reminder, int timeIndex) onTake;

  @override
  Widget build(BuildContext context) {
    if (reminders.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        alignment: Alignment.center,
        child: Text(
          'No active reminders',
          style: AppTextStyles.caption.copyWith(
            color: AppColors.grey,
          ),
        ),
      );
    }

    return Column(
      children: [
        ...reminders.expand<Widget>((reminder) {
          if (reminder.times.isEmpty) return const <Widget>[];
          return reminder.times.asMap().entries.map((entry) {
            final taken = takenToday.any(
              (l) =>
                  l.reminderId == reminder.id && l.timeIndex == entry.key,
            );
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Iconsax.health,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reminder.medicineName,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${reminder.dosage} · ${HealthReadingUtils.formatTime(entry.value)}',
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 11,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: taken
                        ? Container(
                            key: ValueKey('taken-${reminder.id}-${entry.key}'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.green,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Taken',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.green,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : GestureDetector(
                            onTap: () => onTake(reminder, entry.key),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Not taken',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            );
          });
        }).toList(),
      ],
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs({required this.selected, required this.onChanged});

  final _HealthPeriod selected;
  final ValueChanged<_HealthPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _HealthPeriod.values.map((period) {
        final isSelected = period == selected;
        final label = switch (period) {
          _HealthPeriod.today => 'Today',
          _HealthPeriod.week => 'Week',
          _HealthPeriod.month => 'Month',
          _HealthPeriod.year => 'Year',
        };
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: GestureDetector(
              onTap: () => onChanged(period),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color:
                        isSelected ? AppColors.primary : AppColors.lightBlue,
                  ),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? AppColors.white : AppColors.grey,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ToolGrid extends StatelessWidget {
  const _ToolGrid({required this.onOpen, required this.repository});

  final void Function(Widget screen, String routeName) onOpen;
  final HealthRepository repository;

  @override
  Widget build(BuildContext context) {
    final tools = <_ToolItem>[
      _ToolItem('BMI', Iconsax.chart, () {
        onOpen(BmiCalculatorScreen(repository: repository), '/health/bmi');
      }),
      _ToolItem('Calorie', Iconsax.cake, () {
        onOpen(
          CalorieCalculatorScreen(repository: repository),
          '/health/calories',
        );
      }),
      _ToolItem('Water', Iconsax.glass, () {
        onOpen(WaterIntakeScreen(repository: repository), '/health/water');
      }),
      _ToolItem('Glucose', Iconsax.drop, () {
        onOpen(
          BloodSugarTrackerScreen(repository: repository),
          '/health/blood-sugar',
        );
      }),
      _ToolItem('Heart', Iconsax.heart, () {
        onOpen(
          BloodPressureTrackerScreen(repository: repository),
          '/health/blood-pressure',
        );
      }),
      _ToolItem('Temp', Iconsax.heart, () {
        onOpen(
          BloodPressureTrackerScreen(repository: repository),
          '/health/temperature',
        );
      }),
      _ToolItem('Sleep', Iconsax.moon, () {
        onOpen(
          WeightTrackerScreen(repository: repository),
          '/health/sleep',
        );
      }),
      _ToolItem('Weight', Iconsax.weight, () {
        onOpen(WeightTrackerScreen(repository: repository), '/health/weight');
      }),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tools.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (context, index) {
        final tool = tools[index];
        return GestureDetector(
          onTap: tool.onTap,
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.lightBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  tool.icon,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tool.label,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: 11,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ToolItem {
  const _ToolItem(this.label, this.icon, this.onTap);

  final String label;
  final IconData icon;
  final VoidCallback onTap;
}
