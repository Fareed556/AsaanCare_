# AsaanCare Phase 6 — Code Quality Review Report

**Date:** 1 July 2026  
**Scope:** `lib/` (153 Dart files)  
**Method:** Static analysis, grep patterns, file-size audit, repository/screen structure review  
**Verification:** `dart analyze lib` — 4 info (deprecated `dart:html` / `dart:js` in web maps loader); `flutter test` — **5/5 pass**

---

## Executive Summary

| Metric | Score |
|--------|-------|
| **Overall code quality** | **6.4 / 10** |
| **Naming & readability** | 7 / 10 |
| **Maintainability** | 6 / 10 |
| **Documentation & comments** | 6.5 / 10 |
| **Error handling** | 5.5 / 10 |
| **Encapsulation / abstractions** | 6 / 10 |

AsaanCare shows **intentional architecture for a backend swap** (repository interfaces, local implementations, `// BACKEND SWAP` comments) and reasonable Flutter hygiene (`mounted` checks, no `print()` leakage, emerging shared widgets). Main debt: **security/auth gaps in service layer**, **parallel dead notification stack**, **god-files (500–990 lines)**, **copy-pasted health screen async logic**, and **inconsistent design-token usage**.

| Severity | Count |
|----------|-------|
| Critical | 4 |
| High | 12 |
| Medium | 14 |
| Low | 8 |

---

## Critical — Must Refactor

### C1 — Demo credentials in source control

**Files:** `lib/config/dev_auth_credentials.dart`, `lib/services/auth_service.dart`

Plaintext email/password committed to repo. Debug login is gated by `kDebugMode`, but strings still compile into release web bundles.

**Refactor:** Remove from source; use `--dart-define`, gitignored env, or conditional imports. Never ship real credentials in Dart constants.

---

### C2 — Plain-text password storage in auth singleton

**File:** `lib/services/auth_service.dart` (L18, L60, L85, L98)

`registeredPassword` stored and compared as raw `String`. No hashing, secure storage, or token model.

**Refactor:** Introduce `AuthSession` / token abstraction; hash passwords server-side; use `flutter_secure_storage` for tokens when backend arrives.

---

### C3 — Broken repository encapsulation in chat

**Files:** `lib/repositories/chat_repository.dart`, `lib/repositories/local_chat_repository.dart`, `lib/screens/consultation/chat_screen.dart`

`addDoctorReply` exists on `LocalChatRepository` but not on `ChatRepository`. Screen downcasts:

```dart
LocalChatRepository? get _localRepo =>
    widget.repository is LocalChatRepository ? ...
```

**Refactor:** Add `receiveMessage` / stream to interface; remove `is LocalChatRepository` cast. Simulation belongs inside local repo via interface.

---

### C4 — Logout does not clear auth session

**Files:** `lib/screens/profile/profile_screen.dart` (L104–111), `lib/services/auth_service.dart` (L101–111)

`_logout()` only calls `UserProfileStore.clearActiveProfile()`. `clearRegistrationState()` exists but is **never called**.

**Refactor:** Call `AuthService.instance.clearRegistrationState()` (and wipe user-scoped local data) from logout.

---

## High — Should Refactor Soon

### H1 — Duplicate, divergent notification systems

| Active stack | Legacy / unused |
|--------------|-----------------|
| `NotificationModel` + `NotificationStore` | `AppNotification` + `NotificationService` |
| Used by `notifications_screen.dart`, `home_screen.dart` | Used only by `notifications_sheet.dart` |

`showNotificationsSheet()` has **zero call sites**.

**Refactor:** Delete `NotificationService`, `AppNotification`, `notifications_sheet.dart`; consolidate on `NotificationStore`.

---

### H2 — Oversized files / god-widgets (>500 lines)

| File | ~Lines | Concern |
|------|--------|---------|
| `prescription_detail_screen.dart` | 989 | 10+ private tab widgets in one file |
| `doctor_profile_screen.dart` | 830 | Booking, schedule, map, chat combined |
| `home_screen.dart` | 622 | Search, promos, appointments, quick grid |
| `health_dashboard_screen.dart` | 611 | Dashboard + period UI + tool routing |
| `payments_screen.dart` | 575 | Tabs, wallet, methods, transactions |
| `book_appointment_screen.dart` | 571 | Calendar + form + booking flow |
| `pharmacy_screen.dart` | 561 | Catalog, search, cart badge, Rx upload |
| `local_health_repository.dart` | 541 | All health persistence in one class |
| `schedule_calendar.dart` | 526 | Month grid + week row + slot chips |
| `signup_screen.dart` | 500 | Full registration UI + validation |

**Refactor:** Split into feature folders (`prescription_detail/tabs/`, `doctor_profile/booking_section.dart`, etc.). Target **<300 lines** per screen file.

---

### H3 — Health tracker async boilerplate duplicated (6+ screens)

Repeated pattern: `_load` → loading → try/catch → error; `_save`/`_delete` with `_isSaving`.

**Files:** `bmi_calculator_screen.dart`, `weight_tracker_screen.dart`, `blood_pressure_tracker_screen.dart`, `blood_sugar_tracker_screen.dart`, `calorie_calculator_screen.dart`, `water_intake_screen.dart`

Partial mitigation: `health_tool_widgets.dart` (`HealthToolScaffold`, `HealthStateView`, etc.) — UI only, not async logic.

**Refactor:** Extract `HealthAsyncScreenMixin` or `HealthTrackerController<T>` for load/mutation/error/saving state.

---

### H4 — Widespread silent / opaque error handling

**Empty catches:**
- `country_code_selector.dart` (L28, L92) — `catch (_) {}`
- `order_tracking_screen.dart` (L73) — `catch (_) {}`
- `local_health_repository.dart` (L83, L249) — corrupt JSON entries swallowed

**Generic `catch (_)` without logging:** 40+ sites across auth, health, payments, repositories.

**Refactor:** Introduce `AppLogger` (debug-only); never empty catch without comment; repositories should log corruption and optionally surface degraded state.

---

### H5 — Avatar URL helper bypassed (6+ copies)

**Canonical:** `lib/constants/app_image_assets.dart` — `avatarFor(name)`

**Duplicates:** `prescription_detail_screen.dart`, `prescriptions_list_screen.dart`, `dummy_prescriptions.dart`, `dummy_medicines.dart`, `patient_profile.dart` (different color params).

**Refactor:** Replace all inline `ui-avatars.com` URLs with `AppImageAssets.avatarFor()`.

---

### H6 — Improper async: recursive simulation without cancellation

**File:** `order_tracking_screen.dart` (L54–73)

`_simulateProgress()` recurses via `Future.delayed`; no `dispose()` cancellation; errors swallowed.

**Refactor:** Use cancellable `Timer` or `StreamSubscription`; cancel in `dispose()`; show errors to user.

---

### H7 — Cross-layer coupling: wallet imports health model for IDs

**Files:** `health_data.dart` (`newId()`), `wallet.dart`, `local_wallet_repository.dart`

Wallet domain depends on health domain for a generic utility.

**Refactor:** Extract `lib/utils/id_generator.dart`.

---

### H8 — Repository layer depends on Flutter UI types

**Files:** `health_repository.dart`, `local_health_repository.dart` — import `material.dart` for `TimeOfDay`

**Refactor:** Use `{hour, minute}` DTO in repository; map to `TimeOfDay` only in UI.

---

### H9 — Inconsistent dependency injection / duplicate repository instances

**Centralized (good):** `app_routes.dart` — `_pharmacyDeps()` caches repos

**Ad hoc (bad):** `pharmacy_screen.dart`, `cart_screen.dart`, `checkout_screen.dart`, `prescription_detail_screen.dart` each construct own `LocalMedicinesRepository()` / `LocalCartRepository()` when not injected — cart can desync.

**Refactor:** Single DI root (Provider/Riverpod/GetIt) or always pass deps from `_pharmacyDeps()`.

---

### H10 — Debug consultation bypass in production code path

**File:** `join_call_button.dart` (L129–144) — long-press enables `_debugBypass` (guarded by `kDebugMode`)

**Refactor:** Wrap in `assert` or remove before release; verify tree-shaking.

---

### H11 — Fixed debug OTP

**File:** `auth_service.dart` (L29–30) — `'123456'` in debug

Acceptable for local QA; must not ship enabled in production profile builds.

---

### H12 — Misleading period selector (UI without data logic)

**File:** `health_dashboard_screen.dart` — `_HealthPeriod` tabs change UI but `_load()` always fetches **today only**; week/month/year show “Trend view coming soon.”

**Refactor:** Wire period into repository queries or hide tabs until implemented.

---

## Medium — Refactor When Touching Area

### M1 — Import style inconsistency

`app_routes.dart` uses `package:asaancare/...`; most screens use relative `../../...`.

**Refactor:** Standardize on `package:asaancare/...`.

---

### M2 — Magic route strings outside `AppRoutes`

**File:** `payments_screen.dart` — `RouteSettings(name: '/top-up')`, `'/add-payment-method'`

**Refactor:** Add `AppRoutes.topUp`, `AppRoutes.addPaymentMethod`.

---

### M3 — Typography token bypass (~50 files, 150+ inline `GoogleFonts.poppins`)

**Token file:** `app_text_styles.dart`

**Refactor:** Extend `AppTextStyles` (`tabLabel`, `chipLabel`, `price`); migrate screens; consider lint rule.

---

### M4 — Magic numbers / hardcoded spacing

**Exists:** `app_spacing.dart` (`screenHorizontal = 20`)

**Hardcoded:** `20` padding in 13+ files; chart height `80`; pulse `1200`/`1400` ms; water max `24` duplicated in `water_intake_screen.dart` and `local_health_repository.dart`.

**Refactor:** `health_constants.dart` for domain limits; use `AppSpacing` everywhere.

---

### M5 — Inline date formatting instead of utility

**Utility exists:** `utils/date_time_format.dart`

**Manual `d/m/y`:** `bmi_calculator_screen.dart`, `weight_tracker_screen.dart`, `notifications_screen.dart`

**Refactor:** Add `formatDateNumeric()` to shared util.

---

### M6 — Inconsistent feedback API

**Centralized:** `AppSnackBar`

**Raw `ScaffoldMessenger`:** `book_appointment_screen.dart`, `medical_records_screen.dart`, `social_auth_section.dart`, others

**Refactor:** Route all user feedback through `AppSnackBar`.

---

### M7 — `Future.wait` with untyped tuple destructuring

**Files:** `health_dashboard_screen.dart`, `payments_screen.dart` — `results[0] as int`

**Refactor:** Use Dart records or named parallel awaits.

---

### M8 — Monolithic `health_data.dart` (425 lines)

Private `_readString`, `_readInt`, etc. duplicated conceptually with `wallet.dart`, `prescription.dart`.

**Refactor:** Shared `json_readers.dart`; split into `models/health/` folder.

---

### M9 — Profile display name frozen at construction

**File:** `profile_screen.dart` — `final String _displayName = AuthService.instance.displayName`

Won't reflect auth changes without profile store.

**Refactor:** Read from `AuthService` or `UserProfileStore` at build time.

---

### M10 — `Gender` enum scoped to signup only

**File:** `signup_screen.dart` — stored as string in `AuthService`

**Refactor:** Move to `models/user_profile.dart`.

---

### M11 — TODO / backend integration debt (tracked)

| File | Note |
|------|------|
| `call_screen.dart` | WebRTC placeholder |
| `waiting_room_screen.dart` | Simulated doctor join |
| `book_appointment_screen.dart` | `Future.delayed` booking |
| `maps_service.dart` | API key placeholder |
| `medical_records_screen.dart` | Mobile preview/download |
| `web_file_helper_stub.dart` | Mobile stub |

---

### M12 — Limited documentation on public APIs

**Well documented:** Repository swap headers, `MapsService`, `DevAuthCredentials` warning

**Missing:** Most screens, model fields, utilities lack `///` docs

**Refactor:** Document repository interfaces and models for backend handoff.

---

### M13 — `NotificationStore` redundant dummy mapping

Maps `DummyNotifications.initial` field-by-field into identical shapes.

**Refactor:** Use dummy list directly or load from JSON once.

---

### M14 — Chat auto-reply simulates doctor in UI layer

**File:** `chat_screen.dart` — timer-based fake reply with inline `ChatMessage` construction

**Refactor:** Move simulation to `LocalChatRepository` via interface method.

---

## Low — Nice to Have

| ID | Finding | Refactor |
|----|---------|----------|
| L1 | Private enums duplicated per screen (`_ConsultationType`, `_HealthPeriod`, `_WaitingPhase`) | Share domain enums where concepts overlap |
| L2 | `PrescriptionDetailScreen` tab widgets could receive repos via inherited widget | Improve testability after file split |
| L3 | **Positive:** `local_wallet_repository.dart` mutation queue prevents race conditions | Replicate for cart/order if needed |
| L4 | **Positive:** `main.dart` text scaler clamp (0.85–1.3) | Keep; extend to reduce-motion |
| L5 | No `print()` in `lib/` | Maintain |
| L6 | Single `ignore_for_file` on `web_file_helper_web.dart` | Appropriate platform split |
| L7 | **Positive:** `health_tool_widgets.dart` extraction underway | Extend to async logic |
| L8 | **Positive:** `mounted` checks consistently applied before `setState` | Maintain |

---

## Category Matrix

| Category | Critical | High | Medium | Low |
|----------|----------|------|--------|-----|
| Security / auth (code layer) | 2 | 1 | 0 | 0 |
| Encapsulation / abstractions | 1 | 3 | 3 | 1 |
| Code duplication | 0 | 2 | 4 | 0 |
| Large files / long methods | 0 | 1 | 1 | 0 |
| Error handling | 0 | 1 | 1 | 0 |
| Magic strings / numbers | 0 | 0 | 3 | 1 |
| Naming / readability | 0 | 0 | 2 | 1 |
| Documentation | 0 | 0 | 1 | 1 |
| Unused / dead code | 0 | 1 | 1 | 0 |
| Async usage | 0 | 1 | 1 | 0 |
| Misleading UI logic | 0 | 1 | 0 | 0 |

---

## Unused Code Inventory

| Item | Location | Status |
|------|----------|--------|
| `NotificationService` | `lib/services/notification_service.dart` | Superseded by `NotificationStore` |
| `AppNotification` | `lib/models/app_notification.dart` | Superseded by `NotificationModel` |
| `showNotificationsSheet` | `lib/widgets/notifications/notifications_sheet.dart` | Zero call sites |
| `clearRegistrationState` | `lib/services/auth_service.dart` | Defined, never called |
| `open_file` package | `pubspec.yaml` | No usage in `lib/` |

---

## Prioritized Refactor Roadmap

### Sprint 1 — Security & correctness (1–2 days)

1. Remove/strip `DevAuthCredentials` from release builds
2. Wire `clearRegistrationState()` into logout
3. Fix chat repository abstraction (remove downcast)
4. Add dispose/cancellation to `order_tracking_screen.dart`
5. Replace empty catch blocks with logging + user feedback

### Sprint 2 — Dedup & DI (2–3 days)

1. Delete legacy notification stack
2. Consolidate avatar URLs → `AppImageAssets`
3. Extract `utils/id_generator.dart`
4. Single pharmacy DI graph
5. Extract shared health async mixin

### Sprint 3 — File splits (3–5 days)

1. Split `prescription_detail_screen.dart` into tab files
2. Split `doctor_profile_screen.dart`, `home_screen.dart`, `payments_screen.dart`
3. Split `local_health_repository.dart` by domain

### Sprint 4 — Consistency polish (ongoing)

1. Migrate `GoogleFonts.poppins` → `AppTextStyles`
2. Unify snackbars → `AppSnackBar`
3. Add missing `AppRoutes` constants
4. Standardize imports to `package:asaancare/...`
5. Document repository interfaces for backend team

**Estimated effort to reach 8/10 code quality:** ~2–3 weeks focused refactor (excluding backend integration).

---

## Positive Observations

- Repository interfaces with `// BACKEND SWAP` comments — clear handoff contract
- `HealthToolScaffold` / `HealthStateView` — good widget extraction direction
- `MainShell` lazy tab building — performance-conscious
- Wallet mutation serialization — race-condition prevention model
- Centralized theme tokens (`AppColors`, `AppSpacing`, `AppTextStyles`)
- Consistent `mounted` checks after async gaps
- No debug `print()` leakage in production code paths

---

*End of Phase 6 report.*
