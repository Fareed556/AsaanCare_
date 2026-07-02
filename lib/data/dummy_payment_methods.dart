import '../models/wallet.dart';

class PaymentMethodsData {
  PaymentMethodsData._();

  static const List<SavedPaymentMethod> methods = [
    SavedPaymentMethod(
      id: 'pm-visa',
      type: PaymentMethodType.visa,
      label: '•••• 1234',
      isDefault: true,
    ),
    SavedPaymentMethod(
      id: 'pm-jazzcash',
      type: PaymentMethodType.jazzcash,
      label: '0300 1234567',
      isDefault: false,
    ),
    SavedPaymentMethod(
      id: 'pm-easypaisa',
      type: PaymentMethodType.easypaisa,
      label: '0300 7654321',
      isDefault: false,
    ),
    SavedPaymentMethod(
      id: 'pm-meezan',
      type: PaymentMethodType.bankTransfer,
      label: '•••• 5678',
      isDefault: false,
    ),
  ];

  static SavedPaymentMethod? findById(String id) {
    try {
      return methods.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }
}
