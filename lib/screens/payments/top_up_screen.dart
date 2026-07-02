import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/wallet.dart';
import '../../repositories/local_wallet_repository.dart';
import '../../repositories/wallet_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/common/section_card.dart';
import '../../widgets/inputs/auth_text_field.dart';

class TopUpScreen extends StatefulWidget {
  TopUpScreen({super.key, WalletRepository? walletRepository})
      : _walletRepository = walletRepository ?? LocalWalletRepository();

  final WalletRepository _walletRepository;

  @override
  State<TopUpScreen> createState() => _TopUpScreenState();
}

class _TopUpScreenState extends State<TopUpScreen> {
  static const _presets = [500.0, 1000.0, 2000.0, 5000.0];

  final _customController = TextEditingController();
  List<SavedPaymentMethod> _methods = [];
  double? _selectedPreset;
  String? _selectedMethodId;
  bool _loading = true;
  bool _paying = false;
  bool _success = false;

  @override
  void initState() {
    super.initState();
    _customController.addListener(_onCustomChanged);
    _load();
  }

  @override
  void dispose() {
    _customController.removeListener(_onCustomChanged);
    _customController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final methods = await widget._walletRepository.getSavedPaymentMethods();
    if (!mounted) return;
    setState(() {
      _methods = methods;
      _selectedMethodId = methods.isEmpty
          ? null
          : methods
              .firstWhere(
                (m) => m.isDefault,
                orElse: () => methods.first,
              )
              .id;
      _loading = false;
    });
  }

  double? get _amount {
    if (_selectedPreset != null) return _selectedPreset;
    final custom = double.tryParse(_customController.text.trim());
    if (custom == null || custom <= 0) return null;
    return custom;
  }

  Future<void> _payNow() async {
    if (_paying || _success) return;
    final amount = _amount;
    final methodId = _selectedMethodId;
    if (amount == null) {
      AppSnackBar.error(context, 'Enter a valid amount');
      return;
    }
    if (methodId == null) {
      AppSnackBar.error(context, 'Add a payment method first');
      return;
    }

    setState(() => _paying = true);
    try {
      await widget._walletRepository.topUp(amount, methodId);
      if (!mounted) return;
      setState(() {
        _paying = false;
        _success = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => _paying = false);
        AppSnackBar.error(context, 'Top up failed. Please try again.');
      }
    }
  }

  void _selectPreset(double value) {
    setState(() {
      _selectedPreset = value;
      _customController.clear();
    });
  }

  void _onCustomChanged() {
    if (_selectedPreset != null && _customController.text.isNotEmpty) {
      setState(() => _selectedPreset = null);
    }
  }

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
          onPressed: _success ? null : () => Navigator.maybePop(context),
        ),
        title: Text('Top Up Wallet', style: AppTextStyles.screenTitle),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _success
              ? _SuccessView(amount: _amount ?? 0)
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    AppSpacing.sm,
                    AppSpacing.screenHorizontal,
                    100,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Select Amount', style: AppTextStyles.sectionTitle),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: _presets.map((amount) {
                          final selected = _selectedPreset == amount;
                          return ChoiceChip(
                            label: Text('Rs. ${amount.toStringAsFixed(0)}'),
                            selected: selected,
                            onSelected: (_) => _selectPreset(amount),
                            selectedColor:
                                AppColors.primary.withValues(alpha: 0.15),
                            labelStyle: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.dark,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.lightBlue,
                            ),
                            backgroundColor: AppColors.white,
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AuthTextField(
                        controller: _customController,
                        hintText: 'Custom amount',
                        labelText: 'Or enter custom amount',
                        prefixIcon: Iconsax.money,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: AppSpacing.sectionGap),
                      Text('Payment Method', style: AppTextStyles.sectionTitle),
                      const SizedBox(height: AppSpacing.md),
                      if (_methods.isEmpty)
                        SectionCard(
                          child: Text(
                            'No saved payment methods. Add one from the Payments tab.',
                            style: AppTextStyles.caption,
                          ),
                        )
                      else
                        ..._methods.map(
                          (method) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: _MethodTile(
                              method: method,
                              selected: _selectedMethodId == method.id,
                              onTap: () => setState(
                                () => _selectedMethodId = method.id,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
      bottomNavigationBar: _success
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                child: PrimaryButton(
                  label: 'Pay Now',
                  isLoading: _paying,
                  onPressed: _payNow,
                ),
              ),
            ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.8, end: 1),
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.tick_circle5,
                  color: AppColors.green,
                  size: 48,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Top Up Successful!',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Rs. ${amount.toStringAsFixed(0)} added to your wallet',
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final SavedPaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(_iconFor(method.type), color: AppColors.primary),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_labelFor(method), style: AppTextStyles.bodyMedium),
                if (method.isDefault)
                  Text('Default', style: AppTextStyles.caption),
              ],
            ),
          ),
          Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? AppColors.primary : AppColors.grey,
          ),
        ],
      ),
    );
  }
}

IconData _iconFor(PaymentMethodType type) {
  return switch (type) {
    PaymentMethodType.visa || PaymentMethodType.mastercard => Iconsax.card,
    PaymentMethodType.jazzcash || PaymentMethodType.easypaisa => Iconsax.mobile,
    PaymentMethodType.bankTransfer => Iconsax.bank,
  };
}

String _labelFor(SavedPaymentMethod method) {
  return switch (method.type) {
    PaymentMethodType.visa => 'Visa ${method.label}',
    PaymentMethodType.mastercard => 'Mastercard ${method.label}',
    PaymentMethodType.jazzcash => 'JazzCash ${method.label}',
    PaymentMethodType.easypaisa => 'EasyPaisa ${method.label}',
    PaymentMethodType.bankTransfer => 'Bank ${method.label}',
  };
}
