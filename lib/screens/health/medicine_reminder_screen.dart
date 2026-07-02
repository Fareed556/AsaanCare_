import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/health_data.dart';
import '../../repositories/health_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/health_reading_utils.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/section_card.dart';
import 'health_tool_widgets.dart';

class MedicineReminderScreen extends StatefulWidget {
  const MedicineReminderScreen({super.key, required this.repository});

  final HealthRepository repository;

  @override
  State<MedicineReminderScreen> createState() => _MedicineReminderScreenState();
}

class _MedicineReminderScreenState extends State<MedicineReminderScreen> {
  List<MedicineReminder> _reminders = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final reminders = await widget.repository.getMedicineReminders();
      if (!mounted) return;
      setState(() {
        _reminders = reminders;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = "Couldn't load medicine reminders";
      });
    }
  }

  Future<void> _showForm({MedicineReminder? existing}) async {
    if (_isSaving) return;
    final nameController = TextEditingController(text: existing?.medicineName);
    final dosageController = TextEditingController(text: existing?.dosage);
    final times = List<TimeOfDay>.from(existing?.times ?? [const TimeOfDay(hour: 8, minute: 0)]);
    var isActive = existing?.isActive ?? true;
    var isSaving = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.viewInsetsOf(context).bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    existing == null ? 'Add Reminder' : 'Edit Reminder',
                    style: AppTextStyles.sectionTitle,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Medicine name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: dosageController,
                    decoration: const InputDecoration(
                      labelText: 'Dosage',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...times.asMap().entries.map(
                    (entry) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Time ${entry.key + 1}: ${HealthReadingUtils.formatTime(entry.value)}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Iconsax.clock),
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: entry.value,
                          );
                          if (picked != null) {
                            setSheetState(() => times[entry.key] = picked);
                          }
                        },
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setSheetState(
                        () => times.add(const TimeOfDay(hour: 12, minute: 0)),
                      );
                    },
                    icon: const Icon(Iconsax.add),
                    label: const Text('Add time'),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: isActive,
                    onChanged: (v) => setSheetState(() => isActive = v),
                  ),
                  PrimaryButton(
                    label: 'Save',
                    isLoading: isSaving,
                    onPressed: () async {
                      if (isSaving) return;
                      final name = nameController.text.trim();
                      final dosage = dosageController.text.trim();
                      if (name.isEmpty) {
                        AppSnackBar.error(context, 'Enter a medicine name');
                        return;
                      }
                      setSheetState(() => isSaving = true);
                      final reminder = MedicineReminder(
                        id: existing?.id ?? newId(),
                        medicineName: name,
                        dosage: dosage,
                        times: times,
                        startDate: existing?.startDate ?? DateTime.now(),
                        endDate: existing?.endDate,
                        isActive: isActive,
                      );
                      try {
                        if (existing == null) {
                          await widget.repository.addMedicineReminder(reminder);
                        } else {
                          await widget.repository.updateMedicineReminder(reminder);
                        }
                        if (context.mounted) Navigator.pop(context);
                        await _load();
                      } catch (_) {
                        if (context.mounted) {
                          AppSnackBar.error(
                            context,
                            "Couldn't save reminder",
                          );
                        }
                      } finally {
                        if (context.mounted) {
                          setSheetState(() => isSaving = false);
                        }
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    nameController.dispose();
    dosageController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HealthToolScaffold(
      title: 'Medicine Reminders',
      trailing: IconButton(
        icon: const Icon(Iconsax.add, color: AppColors.primary),
        onPressed: () => _showForm(),
      ),
      child: HealthStateView(
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRetry: _load,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_reminders.isEmpty)
              const HealthEmptyState(message: 'No reminders yet')
            else
              ..._reminders.map(
                (r) => SectionCard(
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.medicineName,
                              style: AppTextStyles.bodyMedium,
                            ),
                          ),
                          Switch(
                            value: r.isActive,
                            onChanged: _isSaving
                                ? null
                                : (v) => _toggleReminder(r, v),
                          ),
                        ],
                      ),
                      Text(r.dosage, style: AppTextStyles.caption),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        r.times.map(HealthReadingUtils.formatTime).join(' · '),
                        style: AppTextStyles.caption,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: _isSaving
                                ? null
                                : () => _showForm(existing: r),
                            child: const Text('Edit'),
                          ),
                          TextButton(
                            onPressed:
                                _isSaving ? null : () => _deleteReminder(r.id),
                            child: const Text(
                              'Delete',
                              style: TextStyle(color: AppColors.danger),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleReminder(MedicineReminder reminder, bool isActive) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.repository.updateMedicineReminder(
        MedicineReminder(
          id: reminder.id,
          medicineName: reminder.medicineName,
          dosage: reminder.dosage,
          times: reminder.times,
          startDate: reminder.startDate,
          endDate: reminder.endDate,
          isActive: isActive,
        ),
      );
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't update reminder");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteReminder(String id) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.repository.deleteMedicineReminder(id);
      await _load();
    } catch (_) {
      if (mounted) AppSnackBar.error(context, "Couldn't delete reminder");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
