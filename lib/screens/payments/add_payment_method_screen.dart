import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/wallet.dart';
import '../../repositories/local_wallet_repository.dart';
import '../../repositories/wallet_repository.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/app_snackbar.dart';
import '../../widgets/inputs/auth_text_field.dart';

class AddPaymentMethodScreen extends StatefulWidget {
  AddPaymentMethodScreen({super.key, WalletRepository? walletRepository})
      : _walletRepository = walletRepository ?? LocalWalletRepository();

  final WalletRepository _walletRepository;

  @override
  State<AddPaymentMethodScreen> createState() => _AddPaymentMethodScreenState();
}

class _AddPaymentMethodScreenState extends State<AddPaymentMethodScreen> {
  PaymentMethodType _type = PaymentMethodType.visa;
  final _labelController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  String get _hintText {
    return switch (_type) {
      PaymentMethodType.visa ||
      PaymentMethodType.mastercard ||
      PaymentMethodType.bankTransfer =>
        '•••• 1234',
      PaymentMethodType.jazzcash || PaymentMethodType.easypaisa =>
        '0300 1234567',
    };
  }

  String get _labelFieldTitle {
    return switch (_type) {
      PaymentMethodType.visa ||
      PaymentMethodType.mastercard ||
      PaymentMethodType.bankTransfer =>
        'Account / card number',
      PaymentMethodType.jazzcash || PaymentMethodType.easypaisa => 'Mobile number',
    };
  }

  Future<void> _save() async {
    if (_saving) return;
    final label = _labelController.text.trim();
    if (label.isEmpty) {
      AppSnackBar.error(context, 'Please enter account details');
      return;
    }

    setState(() => _saving = true);
    try {
      await widget._walletRepository.addPaymentMethod(
        type: _type,
        label: label,
      );
      if (!mounted) return;
      AppSnackBar.success(context, 'Payment method added');
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, "Couldn't save payment method");
        setState(() => _saving = false);
      }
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
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text('Add Payment Method', style: AppTextStyles.screenTitle),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          AppSpacing.sm,
          AppSpacing.screenHorizontal,
          100,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Method Type', style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: PaymentMethodType.values.map((type) {
                final selected = _type == type;
                return ChoiceChip(
                  avatar: Icon(
                    _iconFor(type),
                    size: 16,
                    color: selected ? AppColors.primary : AppColors.grey,
                  ),
                  label: Text(_typeLabel(type)),
                  selected: selected,
                  onSelected: (_) => setState(() => _type = type),
                  selectedColor: AppColors.primary.withValues(alpha: 0.15),
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.lightBlue,
                  ),
                  backgroundColor: AppColors.white,
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            AuthTextField(
              controller: _labelController,
              hintText: _hintText,
              labelText: _labelFieldTitle,
              prefixIcon: _iconFor(_type),
              keyboardType: _type == PaymentMethodType.jazzcash ||
                      _type == PaymentMethodType.easypaisa
                  ? TextInputType.phone
                  : TextInputType.text,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          child: PrimaryButton(
            label: 'Save Method',
            isLoading: _saving,
            onPressed: _save,
          ),
        ),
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

String _typeLabel(PaymentMethodType type) {
  return switch (type) {
    PaymentMethodType.visa => 'Visa',
    PaymentMethodType.mastercard => 'Mastercard',
    PaymentMethodType.jazzcash => 'JazzCash',
    PaymentMethodType.easypaisa => 'EasyPaisa',
    PaymentMethodType.bankTransfer => 'Bank',
  };
}
