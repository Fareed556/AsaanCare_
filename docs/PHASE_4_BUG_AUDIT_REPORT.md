# AsaanCare Phase 4 — Full Bug Audit Report

**Date:** 1 July 2026  
**Project:** AsaanCare (`lib/`)  
**Scope:** All features + cross-cutting concerns  
**Method:** Source review of routes, screens, repositories, services, widgets, and dummy data  
**Verification:** `dart analyze lib` — 4 info (deprecated `dart:html` in maps loader only; no errors); `flutter test` — **5/5 pass**

---

## Executive Summary

| Severity | Count | Examples |
|----------|-------|----------|
| **Critical** | 6 | Auth not persisted; reset-password unguarded; wallet debited before order; free card checkout; cart race; large files in SharedPreferences |
| **High** | 16 | Profile/login desync; maps broken with placeholder key; appointments don't refresh; double-booking slots |
| **Medium** | 28 | Search limits; stale wallet balance; placeholder tabs; notification state lost |
| **Low** | 22 | Copy/UX mismatches; coming-soon stubs; minor layout/a11y gaps |
| **Info / By design** | 12 | No AI module; insurance correctly absent; many "coming soon" features |

**Top 5 fix now:** persist auth, guard reset-password, atomic checkout + wallet refund, serialize cart writes, move medical uploads off SharedPreferences.

---

## 1. Authentication

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| A1 | **Critical** | Credentials live **only in memory** (`AuthService`). After app restart, real accounts cannot log in (only debug test account works). | `auth_service.dart`, `main.dart` |
| A2 | **Critical** | `/reset-password` has **no OTP gate** — anyone can open route and reset password. | `app_routes.dart`, `reset_password_screen.dart` |
| A3 | **High** | No session restore — `initialRoute` always `/onboarding` even when profile exists in prefs. | `main.dart`, `user_profile_store.dart` |
| A4 | **High** | Profile email/phone edits **don't update** `AuthService` — login still needs original identifier. | `profile_screen.dart`, `auth_service.dart` |
| A5 | **High** | Phone signup stores local number only; login with `+92…` / formatted number **fails**. | `auth_text_field.dart`, `signup_screen.dart`, `login_screen.dart` |
| A6 | **High** | OTP cleared **before** success overlay completes — retry fails if overlay errors. | `otp_verify_screen.dart` |
| A7 | **High** | Logout clears profile but **not** `AuthService.clearRegistrationState()`. | `profile_screen.dart` |
| A8 | **Medium** | Signup **duplicate registration** overwrites verified account in same session. | `signup_screen.dart`, `auth_service.dart` |
| A9 | **Medium** | Terms checkbox uses **stale** `_agreedToTerms` in `onChanged` — Register can stay disabled. | `signup_screen.dart:354–365` |
| A10 | **Medium** | OTP **double-submit** race (auto-submit + manual Verify). | `otp_verify_screen.dart` |
| A11 | **Medium** | Forgot-password email path has **no format validation**. | `forgot_password_screen.dart` |
| A12 | **Medium** | Signup password fields not wired to `Form` validators (snackbar-only errors). | `signup_screen.dart` |
| A13 | **Medium** | OTP Phone/Email toggle is **display-only** — same code, no re-send per channel. | `otp_verify_screen.dart` |
| A14 | **Medium** | Auth back from login/signup after onboarding **exits app** (empty stack). | `onboarding_screen.dart`, `auth_header.dart` |
| A15 | **Low** | OTP screen has **no in-app back** button. | `otp_verify_screen.dart` |
| A16 | **Low** | Terms/Privacy text styled as links but **not tappable**. | `signup_screen.dart` |
| A17 | **Low** | Dev credentials in repo (gated by `kDebugMode` only). | `dev_auth_credentials.dart` |
| A18 | **Info** | Social auth is **coming soon** stub. | `social_auth_section.dart` |

---

## 2. Doctors

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| D1 | **Medium** | Find Doctors **city filter is cosmetic** — list never changes by city. | `find_doctors_screen.dart` |
| D2 | **Medium** | Empty state ignores **active search query** (always mentions specialty). | `find_doctors_screen.dart` |
| D3 | **Low** | Find Doctors search **omits hospital name** (Home search includes it). | `find_doctors_screen.dart` vs `home_screen.dart` |
| D4 | **Low** | Favorite toggle in home search **doesn't refresh UI** (no `setState`). | `home_screen.dart` |
| D5 | **Info** | Doctor avatars use `ui-avatars.com` — OK for web CORS. | `dummy_doctors.dart` |

---

## 3. Appointments

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| AP1 | **High** | Appointments tab is **keep-alive** and reads static data — **doesn't refresh** after booking. | `my_appointments_screen.dart`, `main_shell.dart` |
| AP2 | **High** | Booking **doesn't mark slot booked** in schedule → **double-booking** possible. | `book_appointment_screen.dart`, `local_schedule_repository.dart` |
| AP3 | **Medium** | Reason/note fields collected in UI but **never saved** to `Appointment`. | `book_appointment_screen.dart` |
| AP4 | **Medium** | Cancel in detail updates local state + repo but list tab may show stale data. | `appointment_detail_screen.dart` |
| AP5 | **Low** | Month with no availability falls back to **today** with empty slots (confusing). | `book_appointment_screen.dart` |
| AP6 | **Info** | Join-call window uses timer refresh — **correctly disposed**. | `appointment_detail_screen.dart` |
| AP7 | **Info** | Consultation flow (pre-call → waiting → call → summary) is **simulated**, not real WebRTC. | `call_screen.dart`, `waiting_room_screen.dart` |

---

## 4. Pharmacy

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| PH1 | **Critical** | Wallet **debited before** `createOrder()` — failure leaves **money gone, no order**. | `checkout_screen.dart:107–137` |
| PH2 | **Critical** | Non-wallet payment methods **never charged** — orders complete for free. | `checkout_screen.dart` |
| PH3 | **Critical** | Cart repo has **no mutation queue** — rapid taps can **lose cart updates**. | `local_cart_repository.dart` |
| PH4 | **High** | Cart UI hides orphan lines but **total still includes them**. | `cart_screen.dart`, `local_cart_repository.dart` |
| PH5 | **Medium** | Checkout uses **stale** `_balance` from init, not fresh at place-order. | `checkout_screen.dart` |
| PH6 | **Medium** | **`Medicine.stock` never enforced** at add-to-cart or checkout. | `cart_screen.dart`, `checkout_screen.dart` |
| PH7 | **Medium** | Promo **"Flat 15% OFF / MEDICARE15"** shown but **no discount logic** in checkout. | `pharmacy_screen.dart`, `checkout_screen.dart` |
| PH8 | **Medium** | Search filters full catalog but UI shows **`.take(6)` only** — matches 7+ invisible. | `pharmacy_screen.dart:168` |
| PH9 | **Medium** | Prescription upload is **stub** (file picker + snackbar only). | `pharmacy_screen.dart` |
| PH10 | **Medium** | Order tracking **auto-advances persisted status** — demo mutates real stored orders. | `order_tracking_screen.dart` |
| PH11 | **Medium** | Order tracking timers **not cancelled in dispose** — multiple simulations possible. | `order_tracking_screen.dart` |
| PH12 | **Medium** | App bar back on tracking uses **`popUntil(isFirst)`**; system back goes to cart — **inconsistent**. | `order_tracking_screen.dart`, `checkout_screen.dart` |
| PH13 | **Low** | Mic search button is **coming soon**. | `pharmacy_screen.dart` |
| PH14 | **Low** | Cancelled order shows all steps incomplete (no cancelled UI). | `order_tracking_screen.dart` |

---

## 5. Prescriptions

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| RX1 | **High** | "Buy All Medicines" **skips Rx confirmation** dialog used on medicine detail. | `prescription_detail_screen.dart` |
| RX2 | **Medium** | Always adds **qty 1** — ignores duration/frequency from Rx. | `prescription_detail_screen.dart` |
| RX3 | **Medium** | Matching uses static `MedicinesData` first — can desync from persisted catalog / wrong generic match. | `prescription_detail_screen.dart` |
| RX4 | **Low** | Download / Share / Print are **coming soon** snackbars. | `prescription_detail_screen.dart` |
| RX5 | **Info** | List + detail UI complete; dummy Sana Khan / Dr. Ahmed Raza data OK. | `dummy_prescriptions.dart` |

---

## 6. Health Tools

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| H1 | **Medium** | Week / Month / Year tabs show **"Trend view coming soon"** only — misleading. | `health_dashboard_screen.dart` |
| H2 | **Low** | Medicine reminder edit can **add times but not remove** individual slots. | `medicine_reminder_screen.dart` |
| H3 | **Info** | BMI, weight, BP, sugar, water, calories, reminders — repos tolerate corrupt JSON (tested). | `local_health_repository.dart` |
| H4 | **Info** | Health score / activities / taken-medicine toggles work for Today period. | `health_dashboard_screen.dart` |

---

## 7. Hospital (Map)

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| HO1 | **High** | Maps API key still **`YOUR_KEY_HERE`** on Android manifest + loader. | `AndroidManifest.xml`, `maps_service.dart` |
| HO2 | **High** | Web loader **returns silently** for placeholder key → screen sets `_mapsReady = true` → **blank/broken map, no error**. | `google_maps_loader_web.dart:6`, `hospital_map_screen.dart:45–49` |
| HO3 | **Info** | "Get Directions" / "Call Hospital" via `url_launcher` work without embedded map. | `hospital_map_screen.dart` |

---

## 8. Labs

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| L1 | **Medium** | Home **"Lab Tests"** → coming soon, but Medical Records already has **Lab** filter + seed data — confusing. | `home_screen.dart`, `dummy_records.dart` |
| L2 | **Info** | No standalone lab booking module built. | — |
| L3 | **Info** | Notification "Lab Report Ready" CTA maps to wrong type → **"Read more coming soon"**. | `dummy_notifications.dart`, `notification_detail_screen.dart` |

---

## 9. Wallet

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| W1 | **Critical** | See **PH1** — wallet debit not rolled back on order failure. | `checkout_screen.dart` |
| W2 | **Info** | `LocalWalletRepository` has **`_mutationQueue`** — good pattern (cart should match). | `local_wallet_repository.dart` |
| W3 | **Info** | Top-up + transaction history work locally via SharedPreferences. | `payments_screen.dart`, `top_up_screen.dart` |

---

## 10. Payment

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| P1 | **Critical** | See **PH2** — card/JazzCash/EasyPaisa selections don't charge. | `checkout_screen.dart` |
| P2 | **Medium** | Add payment method — **no format validation** (card/phone/bank). | `add_payment_method_screen.dart` |
| P3 | **Medium** | Top-up custom amount has **no upper bound**. | `top_up_screen.dart` |
| P4 | **Info** | Payments tab refreshes on tab visibility (`TabVisibilityMixin`) — good. | `payments_screen.dart` |
| P5 | **Info** | Insurance section **correctly absent** (per spec). | — |

---

## 11. AI

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| AI1 | **Info** | **No AI/LLM integration** in codebase. Doctor chat uses **canned local replies** (`local_chat_repository.dart`). | — |

---

## 12. Profile

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| PR1 | **High** | See **A4, A7** — profile vs auth desync on edit/logout. | `profile_screen.dart` |
| PR2 | **Medium** | Profile save — **no email regex** (signup has one). | `profile_screen.dart` |
| PR3 | **Medium** | Phone saved without dial code; display adds `+92` cosmetically. | `profile_screen.dart` |
| PR4 | **Low** | Photo change / language picker → **coming soon**. | `profile_screen.dart` |

---

## 13. Notifications

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| N1 | **High** | Read/unread state **in-memory only** — lost on restart. | `notification_store.dart` |
| N2 | **High** | Duplicate systems: `NotificationStore` vs unused `NotificationService` + dead `notifications_sheet.dart`. | multiple |
| N3 | **High** | Several dummy notifications use **wrong `NotificationType`** → wrong CTA ("coming soon"). | `dummy_notifications.dart` |
| N4 | **Medium** | Timestamps show **"0h ago"** for recent items (should use minutes). | `notifications_screen.dart` |
| N5 | **Medium** | "Earlier this week" bucket includes items **older than 7 days**. | `notifications_screen.dart` |
| N6 | **Medium** | Invalid notification ID → bare screen **no AppBar/back**. | `notification_detail_screen.dart` |
| N7 | **Low** | Appointment reminder text vs `dummy_appointments.dart` **time mismatch**. | dummy data |

---

## 14. Settings

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| S1 | **High** | Notifications **switch is fake** — local bool only, not persisted or wired. | `profile_screen.dart` |
| S2 | **Info** | No dedicated Settings screen — settings live on Profile tab. | `profile_screen.dart` |

---

## 15. Search

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| SR1 | **Medium** | Pharmacy search capped at **6 results** (see PH8). | `pharmacy_screen.dart` |
| SR2 | **Medium** | Doctors city filter non-functional (see D1). | `find_doctors_screen.dart` |
| SR3 | **Low** | Home search hint mentions **"symptoms"** but search doesn't cover them. | `home_screen.dart` |
| SR4 | **Low** | Voice search → **coming soon**. | `find_doctors_screen.dart` |

---

## 16. Navigation

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| NAV1 | **High** | No auth/session bootstrap — always onboarding (see A3). | `main.dart` |
| NAV2 | **Medium** | Web **refresh resets to onboarding** — no URL/path routing. | `main.dart`, `app_routes.dart` |
| NAV3 | **Medium** | Invalid route args → error screen; **Go back** may noop on empty stack. | `app_routes.dart` |
| NAV4 | **Info** | Named routes + shared pharmacy deps via static `_pharmacyDeps()` — works but global singleton pattern. | `app_routes.dart` |

---

## 17. Bottom Navigation

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| BN1 | **Low** | Android back on tabs 1–4 **exits app** instead of returning to Home (no `PopScope`). | `main_shell.dart` |
| BN2 | **Info** | `IndexedStack` + keep-alive tabs — good for state retention (also causes stale data bugs). | `main_shell.dart` |

---

## 18. Dialogs

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| DG1 | **Low** | Destructive confirm dialog — cancel not visually distinct enough. | `app_dialog.dart` |
| DG2 | **Info** | Rx confirm dialog on medicine detail works. | `medicine_detail_screen.dart` |

---

## 19. Forms / Validation / Buttons

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| FV1 | **Medium** | Multiple auth/profile validation gaps (see A11–A12, PR2). | auth screens, profile |
| FV2 | **Medium** | Signup terms checkbox stale state (see A9). | `signup_screen.dart` |
| FV3 | **Info** | `PrimaryButton` loading/disabled states implemented correctly. | `primary_button.dart` |
| FV4 | **Info** | OTP pin field + shake widgets work. | `otp_pin_field.dart`, `shake_widget.dart` |

---

## 20. Animations

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| AN1 | **Medium** | No respect for **`MediaQuery.disableAnimations`** / reduce-motion. | `staggered_entrance.dart`, `page_transitions.dart` |
| AN2 | **Info** | `StaggeredEntrance` checks `mounted` — no leak. | `staggered_entrance.dart` |
| AN3 | **Info** | `ScaleTap` uses pointer listeners — no Semantics (see a11y). | `scale_tap.dart` |

---

## 21. Scrolling

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| SC1 | **Info** | Nested scroll views (health dashboard, prescription detail) generally OK. | — |
| SC2 | **Low** | Some screens use fixed bottom padding for FAB/button overlap — manual per screen. | various |

---

## 22. Back Navigation

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| BK1 | **Medium** | Order tracking back inconsistency (see PH12). | `order_tracking_screen.dart` |
| BK2 | **Medium** | Auth stack after onboarding replacement (see A14). | `onboarding_screen.dart` |
| BK3 | **Low** | MainShell back exits app (see BN1). | `main_shell.dart` |

---

## 23. Responsive Layouts

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| RL1 | **Medium** | **No desktop adaptation** — single column + bottom nav on wide screens. | `main_shell.dart`, most screens |
| RL2 | **Low** | Home quick grid fixed **4 columns** — can overflow at extreme text scale. | `home_screen.dart` |
| RL3 | **Low** | Health tools grid fixed **2 columns**. | `health_dashboard_screen.dart` |
| RL4 | **Info** | Onboarding layout tests pass iPhone SE / 14 / Android 6.7". | `onboarding_layout_test.dart` |

---

## 24. Web

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| WEB1 | **Critical** | `dart:io` / `Platform.localeName` in `defaultCountry()` — **web compile/runtime risk**. | `country_code_selector.dart:1,21–29` |
| WEB2 | **High** | Maps placeholder silent success (see HO2). | `google_maps_loader_web.dart` |
| WEB3 | **Medium** | No URL routing / refresh loses state (see NAV2). | `main.dart` |
| WEB4 | **Medium** | Web file preview **revokes blob URL too early** — preview tab may fail. | `web_file_helper_web.dart` |
| WEB5 | **Info** | `main.dart.js` Expando error in console is **Flutter/Dart SDK internal** (text selection / debug), **not app `Expando` usage** — none in `lib/`. | — |
| WEB6 | **Info** | Debug `dart_sdk.js` slowness is **dev-mode only** — use `flutter build web --release` for real perf. | — |

---

## 25. Mobile

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| MO1 | **High** | Medical record **download stub** shows false **"Saved to Downloads"** success. | `medical_records_screen.dart`, `local_records_repository.dart` |
| MO2 | **Medium** | Medical record **preview not implemented** on native. | `medical_records_screen.dart` |
| MO3 | **Critical** | Large uploads **base64 in SharedPreferences** — can fail silently on mobile. | `local_records_repository.dart` |
| MO4 | **Info** | Geolocator / file_picker integrated with permission flows. | `location_service.dart` |

---

## 26. Desktop

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| DS1 | **Medium** | Same as RL1 — no `NavigationRail`, max-width, or multi-column shell. | `main_shell.dart` |
| DS2 | **Info** | Linux/macOS/Windows folders exist but app is **mobile/web-first**. | — |

---

## 27. Medical Records (cross-feature)

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| MR1 | **Critical** | Base64 file storage in prefs (see MO3). | `local_records_repository.dart` |
| MR2 | **High** | Corrupt JSON **not cleared** from prefs (unlike profile store). | `local_records_repository.dart` |
| MR3 | **Medium** | File picker silent fail when `bytes == null`. | `medical_records_screen.dart` |

---

## 28. Consultation / Chat

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| C1 | **Info** | Video/audio call UI is **placeholder** (TODO backend/WebRTC). | `call_screen.dart` |
| C2 | **Info** | Chat sends user message + **simulated doctor reply** after delay. | `chat_screen.dart`, `local_chat_repository.dart` |
| C3 | **Low** | Chat attachments → coming soon. | `chat_screen.dart` |

---

## 29. Performance

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| PF1 | **Medium** | `GoogleFonts.poppins()` called **~100+ times** — no preload/config in `main.dart` → FOUT / extra network on web. | theme + screens |
| PF2 | **Low** | Limited image precache on home (2 promos + 4 doctors). | `home_screen.dart` |
| PF3 | **Info** | `AppNetworkImage` handles non-finite dimensions (fixed earlier). | `app_network_image.dart` |
| PF4 | **Info** | Wallet mutation queue prevents double-tap races (cart lacks this). | `local_wallet_repository.dart` |

---

## 30. Accessibility

| ID | Sev | Issue | File(s) |
|----|-----|-------|---------|
| AX1 | **Medium** | Most tappable tiles use `GestureDetector` / `ScaleTap` **without Semantics**. | `scale_tap.dart`, grids |
| AX2 | **Medium** | Animations ignore **reduce-motion**. | animations |
| AX3 | **Info** | Text scaler clamped **0.85–1.3** — helps layout but limits large-text users. | `main.dart:31–34` |

---

## 31. State / Race / Memory / Null

| Category | Findings |
|----------|----------|
| **Race conditions** | Cart writes (PH3), OTP double-submit (A10), checkout wallet vs order (PH1), order tracking timers (PH11) |
| **State bugs** | Appointments tab stale (AP1), home favorite toggle (D4), notifications not persisted (N1), fake settings switch (S1) |
| **Memory leaks** | Order tracking timers not cancelled (PH11); most other timers/dispose patterns OK |
| **Null issues** | No widespread null crashes found; optional chaining used in repos; invalid notification route edge case (N6) |
| **API bugs** | All repos are local SharedPreferences — "API bugs" manifest as persistence/sync issues above |

---

## 32. Placeholder / "Coming Soon" Inventory

- **Home:** Lab Tests, More hub, voice search
- **Pharmacy:** mic search, Rx upload (partial)
- **Health:** Week/Month/Year trends, calendar
- **Profile:** photo, language
- **Prescriptions:** PDF/Share/Print
- **Records:** mobile preview/download
- **Consultation:** real video, chat attachments
- **Booking:** summary screen
- **Other:** Social auth, promo CTAs, several notification CTAs

---

## Recommended Fix Order

1. **Auth persistence + session bootstrap** (A1, A3, A6)
2. **Checkout atomicity + payment** (PH1, PH2, W1, P1)
3. **Cart serialization** (PH3)
4. **Reset-password guard** (A2)
5. **Maps key handling** (HO1, HO2)
6. **Appointments refresh + slot booking** (AP1, AP2)
7. **Medical records storage** (MR1, MO1)
8. **Notifications unify + persist** (N1–N3)
9. **Web country selector** (WEB1)
10. **Search/UX polish** (PH8, D1, SR*)

---

## Related Reports

| Report | Focus |
|--------|-------|
| [`PHASE_5_UI_UX_REPORT.md`](PHASE_5_UI_UX_REPORT.md) | UI/UX ratings |
| [`PHASE_6_CODE_QUALITY_REPORT.md`](PHASE_6_CODE_QUALITY_REPORT.md) | Code quality & refactor |
| [`PHASE_7_SECURITY_REPORT.md`](PHASE_7_SECURITY_REPORT.md) | Security & privacy |
| [`PHASE_0_1_REPORT.md`](PHASE_0_1_REPORT.md) | Stability & data layer |

---

*End of Phase 4 report.*
