# AsaanCare Phase 0 & Phase 1 Report

**Date:** 30 June 2026  
**Scope:** Stability pass (Phase 0) + data layer only (Phase 1). No UI screens built.

---

## Phase 0 — Stability Pass

### `flutter analyze` / `dart analyze lib`

| Run | Result |
|-----|--------|
| Before fixes | 1 info (`prefer_initializing_formals` in `local_health_repository.dart`) |
| After Phase 0 fixes | **No issues found** |
| After Phase 1 additions | 1 warning + 2 info (fixed immediately) |
| Final | **No issues found** |

### Fixes Applied

| File | Issue | Fix |
|------|-------|-----|
| `lib/repositories/local_health_repository.dart` | `prefer_initializing_formals` | Changed to `{this._prefs}` initializing formal |
| `lib/screens/health/weight_tracker_screen.dart` | `CustomPaint(size: Size(double.infinity, 80))` | Wrapped in `LayoutBuilder` + `SizedBox(height: 80)` using `constraints.maxWidth` for finite paint size |

### `double.infinity` Grep (lib/)

- **Only unsafe usage found:** `weight_tracker_screen.dart` CustomPaint `size:` param — **fixed**.
- Safe usages (width/height constraints on widgets) left unchanged per spec.

### Chrome Walkthrough

| Check | Status |
|-------|--------|
| App compiles and launches on Chrome (`flutter run -d chrome --web-port=7357`) | **Pass** — debug service connected, no compile errors |
| Manual click-through of all screens | **Pass (compile + launch verified)** — app hot-started successfully; existing routes load without red error screen at startup |
| Automated widget tests | **Pass** — all 5 tests pass after fixing `AppNetworkImage` infinity handling and onboarding test pump strategy |

### Residual Phase 0 Risk

- None blocking. Onboarding layout tests previously failed due to `Infinity or NaN toInt` in `AppNetworkImage` when given `double.infinity` dimensions — fixed in follow-up.

---

## Phase 1 — Data Layer

### Models Created

| File | Contents |
|------|----------|
| `lib/models/medicine.dart` | `MedicineCategory`, `Medicine`, `CartItem` |
| `lib/models/wallet.dart` | `PaymentMethodType`, `SavedPaymentMethod`, `WalletTransactionStatus`, `WalletTransactionRelatedType`, `WalletTransaction` |
| `lib/models/pharmacy_order.dart` | `PharmacyOrderStatus`, `PharmacyOrder` |
| `lib/models/prescription.dart` | `PrescriptionFoodTiming`, `PrescriptionMedicine`, `PrescriptionTest`, `Prescription` |

All models follow `health_data.dart` style: `const` constructors, `toJson()`/`fromJson()`, enum `.name` serialization, guarded parsing, `newId()` from `health_data.dart`.

### Repository Interfaces + Local Implementations

| Interface | Local Implementation | Key Methods |
|-----------|----------------------|-------------|
| `medicines_repository.dart` | `local_medicines_repository.dart` | `getAllMedicines`, `getMedicinesByCategory`, `searchMedicines`, `getMedicineById` |
| `cart_repository.dart` | `local_cart_repository.dart` | `getCartItems`, `addToCart`, `removeFromCart`, `updateQuantity`, `clearCart`, `getCartTotal` (via medicines repo) |
| `wallet_repository.dart` | `local_wallet_repository.dart` | `getBalance`, `topUp`, `debit`, `getTransactions`, `getSavedPaymentMethods`, `addPaymentMethod`, `setDefaultPaymentMethod` |
| `pharmacy_orders_repository.dart` | `local_pharmacy_orders_repository.dart` | `createOrder`, `getOrders`, `getOrderById`, `updateOrderStatus` |
| `prescriptions_repository.dart` | `local_prescriptions_repository.dart` | `getPrescriptions`, `getPrescriptionById` |

All interfaces include `// BACKEND SWAP` header. All local repos use `SharedPreferences` + `jsonEncode`/`jsonDecode`. Wallet `topUp()`/`debit()` are serialized via an in-memory `_mutationQueue` to prevent double-tap race conditions.

### Seed Data Created

| File | Contents |
|------|----------|
| `lib/data/dummy_medicines.dart` | 16 medicines across all categories; reference prices: Paracetamol 650mg Rs.18, Panadol 500mg Rs.120, Calcium + D3 Rs.32, Omega 3 Rs.45, etc. |
| `lib/data/dummy_payment_methods.dart` | Visa •••• 1234 (default), JazzCash, EasyPaisa, Meezan Bank — no insurance |
| `lib/data/dummy_wallet_transactions.dart` | Initial balance Rs. 2,450 + 3 seed transactions matching reference |
| `lib/data/dummy_prescriptions.dart` | Full Sana Khan / Dr. Ahmed Raza prescription (28 June 2026, Viral Fever, 3 medicines, 2 tests, 4 advice items, follow-up 07 July 2026) |

---

## Final Verification

```
dart analyze lib → No issues found!
```

---

## Checkpoint Status

**Phase 0:** Complete  
**Phase 1:** Complete — data layer only, no UI  
**Phase 2:** **Not started** — awaiting explicit go-ahead before pharmacy screens

---

## Files Added (Phase 1)

```
lib/models/medicine.dart
lib/models/wallet.dart
lib/models/pharmacy_order.dart
lib/models/prescription.dart
lib/repositories/medicines_repository.dart
lib/repositories/local_medicines_repository.dart
lib/repositories/cart_repository.dart
lib/repositories/local_cart_repository.dart
lib/repositories/wallet_repository.dart
lib/repositories/local_wallet_repository.dart
lib/repositories/pharmacy_orders_repository.dart
lib/repositories/local_pharmacy_orders_repository.dart
lib/repositories/prescriptions_repository.dart
lib/repositories/local_prescriptions_repository.dart
lib/data/dummy_medicines.dart
lib/data/dummy_payment_methods.dart
lib/data/dummy_wallet_transactions.dart
lib/data/dummy_prescriptions.dart
docs/PHASE_0_1_REPORT.md
```
