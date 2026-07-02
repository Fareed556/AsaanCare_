# AsaanCare Phase 10 — Final Comprehensive Audit Report

**Date:** 1 July 2026  
**Project:** AsaanCare Healthcare Flutter App  
**Version:** 1.0.0+1 | Dart ^3.12.0  
**Codebase:** 154 Dart files, ~22,866 lines in `lib/`  
**Verification:** `dart analyze lib` — 4 info; `flutter test` — 5/5 pass

---

## Executive Summary

AsaanCare is a **feature-rich healthcare UI prototype** with clear repository abstractions for a future backend swap. It delivers a credible consumer medical app experience across auth, doctors, appointments, pharmacy, payments, prescriptions, health tools, records, and telehealth flows — all backed by **local SharedPreferences and in-memory mock services**.

**It is not production-ready.** Critical gaps in authentication, authorization, PHI encryption, checkout correctness, and dependency hygiene must be resolved before real patient data or payments.

| Verdict | Statement |
|---------|-----------|
| **Ship to stores?** | **No** |
| **Demo / investor UI?** | **Yes** |
| **Backend integration ready?** | **Partially** — repository seams exist |
| **Estimated effort to production** | **8–14 weeks** (backend + security + bug fixes) |

---

## Scorecard

| Dimension | Score | Grade | Source |
|-----------|-------|-------|--------|
| **Architecture** | **7.0 / 10** | B− | Repository pattern, route hub, theme tokens |
| **Performance** | **6.0 / 10** | C+ | Deferred maps, lazy tabs; google_fonts CDN, god-files |
| **Code Quality** | **6.4 / 10** | C+ | [Phase 6](PHASE_6_CODE_QUALITY_REPORT.md) |
| **Security** | **2.8 / 10** | F | [Phase 7](PHASE_7_SECURITY_REPORT.md) — mock auth, plaintext PHI |
| **UI / UX** | **7.2 / 10** | B | [Phase 5](PHASE_5_UI_UX_REPORT.md) |
| **Maintainability** | **6.0 / 10** | C+ | Duplication, 500–990 line files, dual notification stacks |
| **Scalability** | **5.0 / 10** | D | No backend, no multi-user isolation, global prefs keys |
| **Production Readiness** | **3.2 / 10** | F | [Phase 4 bugs](PHASE_4_BUG_AUDIT_REPORT.md) + security blockers |
| **Dependency Hygiene** | **6.5 / 10** | C+ | [Phase 8](PHASE_8_DEPENDENCY_REPORT.md) — 3 unused packages |
| **Build / Repo Size** | **4.0 / 10** | D | [Phase 9](PHASE_9_BUILD_SIZE_REPORT.md) — 96% is `.dart_tool` cache |

### **Overall weighted score: 5.6 / 10** (Prototype — not production)

---

## Critical Issues (Fix Before Any Real Data)

| ID | Issue | Area | Report |
|----|-------|------|--------|
| C1 | Auth in memory only — lost on restart | Auth | Phase 4 A1, Phase 7 C1 |
| C2 | No route guards / authorization | Security | Phase 7 C2 |
| C3 | PHI in plaintext SharedPreferences (base64 files) | Medical data | Phase 7 C3, Phase 4 MR1 |
| C4 | No per-user data isolation | Privacy | Phase 7 C4 |
| C5 | Demo credentials in source (`dev_auth_credentials.dart`) | Secrets | Phase 7 C5 |
| C6 | Wallet debited before order creation — no refund | Pharmacy | Phase 4 PH1 |
| C7 | Non-wallet checkout charges nothing | Payments | Phase 4 PH2 |
| C8 | Cart SharedPreferences race (no mutation queue) | Pharmacy | Phase 4 PH3 |
| C9 | `/reset-password` unguarded (no OTP gate) | Auth | Phase 4 A2 |
| C10 | `dart:io` in country selector — web risk | Web | Phase 4 WEB1 |
| C11 | Android release signed with debug key | Build | Phase 7 C7 |
| C12 | OTP has no delivery channel in release | Auth | Phase 7 C6 |

---

## High Priority Issues

| ID | Issue | Area |
|----|-------|------|
| H1 | Logout doesn't clear auth or PHI | Auth / Security |
| H2 | Profile vs AuthService desync | Profile |
| H3 | Maps placeholder → silent blank map on web | Hospital |
| H4 | Appointments tab stale after booking | Appointments |
| H5 | Double-booking possible (slots not marked) | Appointments |
| H6 | Medical download shows false success on mobile | Records |
| H7 | Payment methods stored as plaintext labels | Payments |
| H8 | Patient names sent to ui-avatars.com | Privacy |
| H9 | Notification read state not persisted | Notifications |
| H10 | Duplicate notification systems (dead code) | Code quality |
| H11 | Chat repository downcast breaks swap contract | Architecture |
| H12 | Fake notifications toggle on profile | Settings |
| H13 | Prescription "Buy All" skips Rx confirmation | Pharmacy |
| H14 | iOS missing photo/camera/mic privacy strings | Permissions |
| H15 | 3 unused pub packages (`open_file`, `geocoding`, `path_provider`) | Dependencies |

---

## Medium Priority Issues

| Category | Count | Examples |
|----------|-------|----------|
| Validation gaps | 8+ | Login email format, profile save, payment method format |
| Misleading UI | 6+ | Health period tabs, city filter, promo discount |
| Search / UX | 5+ | Pharmacy `.take(6)`, symptoms hint mismatch |
| Error handling | 40+ | Silent `catch (_)` across repos and screens |
| Typography drift | 150+ | Inline `GoogleFonts.poppins` bypassing tokens |
| Navigation | 4+ | Web refresh loses state, order tracking back inconsistency |
| Accessibility | 3+ | Missing Semantics, no reduce-motion |
| Responsive | 3+ | No desktop layout, fixed grids |
| Performance | 2+ | Google Fonts CDN FOUT, limited precache |

---

## Low Priority Issues

- Coming-soon stubs (Lab Tests, voice search, PDF export, social auth)
- OTP screen missing back button
- Terms/Privacy non-tappable links
- Minor timestamp formatting ("0h ago")
- Destructive dialog button styling
- Android back exits app from tabs 1–4
- Appointment reminder dummy data mismatch

---

## Quick Wins (1–3 days each)

| # | Action | Impact |
|---|--------|--------|
| 1 | Remove `open_file`, `geocoding`, `path_provider` from pubspec | Cleaner deps, smaller native surface |
| 2 | Delete `NotificationService`, `AppNotification`, `notifications_sheet.dart` | −2 models, −1 dead widget |
| 3 | Call `clearRegistrationState()` on logout | Auth consistency |
| 4 | Guard `/reset-password` behind OTP verified flag | Security |
| 5 | Compress `doctor.png` (2.25 MB → ~300 KB WebP) | −1.9 MB assets |
| 6 | Exclude `.dart_tool/` + `build/` from ZIP uploads | 135 MB → ~4 MB share size |
| 7 | Consolidate avatar URLs → `AppImageAssets.avatarFor()` | −6 duplicate helpers |
| 8 | Add `AppRoutes.topUp` / `addPaymentMethod` constants | Route consistency |
| 9 | Cancel order-tracking timers in `dispose()` | Memory leak fix |
| 10 | Fix maps placeholder → show error instead of `_mapsReady = true` | UX honesty |

---

## Long-Term Improvements

1. **NestJS (or similar) backend** with JWT + refresh tokens + `flutter_secure_storage`
2. **Encrypted local cache** — SQLCipher / Hive encrypted; never base64 files in prefs
3. **User-scoped storage keys** + full wipe on logout/account switch
4. **Provider / Riverpod DI** — single pharmacy graph, testable controllers
5. **Split god-files** — prescription detail, doctor profile, home, payments
6. **Health async mixin** — deduplicate 6 tracker screens
7. **Bundled Poppins fonts** — remove `google_fonts` CDN dependency
8. **WebRTC telehealth** — replace simulated call/waiting room
9. **PCI tokenization** — Stripe/JazzCash/EasyPaisa gateway integration
10. **HIPAA-aligned privacy** — self-hosted avatars, consent flows, audit logging
11. **Desktop / tablet layouts** — `NavigationRail`, max-width constraints
12. **E2E tests** — Playwright/Patrol for auth, checkout, records flows

---

## Files to Delete

| File | Reason |
|------|--------|
| `lib/services/notification_service.dart` | Superseded by `NotificationStore` |
| `lib/models/app_notification.dart` | Superseded by `NotificationModel` |
| `lib/widgets/notifications/notifications_sheet.dart` | Zero call sites |
| `lib/config/dev_auth_credentials.dart` | Move to env; strip from release builds |

---

## Files to Refactor (Priority Order)

| File | Lines | Action |
|------|-------|--------|
| `prescription_detail_screen.dart` | ~989 | Split into tab widgets folder |
| `doctor_profile_screen.dart` | ~830 | Extract booking, schedule, chat sections |
| `home_screen.dart` | ~622 | Extract search, promos, quick grid |
| `health_dashboard_screen.dart` | ~611 | Extract period logic or hide tabs |
| `payments_screen.dart` | ~575 | Split wallet / methods / transactions |
| `book_appointment_screen.dart` | ~571 | Extract calendar + form |
| `pharmacy_screen.dart` | ~561 | Extract catalog + search |
| `local_health_repository.dart` | ~541 | Split by domain (BMI, water, reminders) |
| `checkout_screen.dart` | — | Atomic wallet + payment logic |
| `auth_service.dart` | — | Token model, no plaintext passwords |
| `chat_screen.dart` | — | Remove `LocalChatRepository` downcast |
| `country_code_selector.dart` | — | Fix web `dart:io` usage |

---

## Files to Split (Target <300 lines each)

```
lib/screens/prescriptions/
  prescription_detail_screen.dart          → shell + imports
  prescription_detail/prescription_tab.dart
  prescription_detail/medicines_tab.dart
  prescription_detail/tests_tab.dart
  prescription_detail/advice_tab.dart
  prescription_detail/follow_up_tab.dart
  prescription_detail/buy_medicines_handler.dart

lib/screens/doctors/
  doctor_profile_screen.dart               → shell
  doctor_profile/booking_section.dart
  doctor_profile/schedule_section.dart
  doctor_profile/about_section.dart
```

---

## Packages to Remove

```yaml
# Immediate removal from pubspec.yaml:
open_file: ^3.5.10       # unused
geocoding: ^3.0.0          # unused
path_provider: ^2.1.5      # not implemented

# Optional removal:
cupertino_icons: ^1.0.8    # no Cupertino widgets
percent_indicator: ^4.2.5  # 1 usage — use CircularProgressIndicator
google_fonts: ^6.3.0       # replace with bundled assets/fonts/
```

---

## Assets to Compress

| Asset | Current | Target | Savings |
|-------|---------|--------|---------|
| `assets/images/doctor.png` | 2.25 MB | ~300 KB WebP | **−1.9 MB** |
| `assets/images/logo.png` | 430 KB | ~100 KB WebP | −330 KB |
| `assets/images/bg.png` | 110 KB | ~40 KB WebP | −70 KB |

---

## Screens to Redesign (UI/UX Priority)

| Screen | Score | Why |
|--------|-------|-----|
| Medical Records | 6.5 | Dense layout, weak empty states |
| Health Dashboard | 6.8 | Misleading period tabs |
| Find Doctors | 7.0 | Fake city filter, voice stub |
| Profile / Settings | 7.0 | Fake notification toggle |
| Onboarding | 7.5 | Good after gradient fix; polish copy |
| **Keep as reference quality** | Pharmacy, Payments, Prescription detail | 8–8.5 |

---

## Performance Optimizations

| Optimization | Effort | Benefit |
|--------------|--------|---------|
| Bundle Poppins locally | 1 day | Faster web startup, offline fonts |
| `GoogleFonts.config.allowRuntimeFetching = false` (interim) | 1 hr | Fail-fast on missing fonts |
| Precache home avatars on tab load | 2 hrs | Smoother home scroll |
| Cart mutation queue (copy wallet pattern) | 4 hrs | Data integrity |
| Deferred import for map screen | 1 day | Smaller initial JS parse |
| `flutter build web --release` for demos | 0 | 60%+ faster than debug |
| Icon subset for Iconsax | 2 days | −0.5–1 MB web font |
| Reduce `StaggeredEntrance` on low-end | 4 hrs | Better FPS on old devices |

---

## Estimated Improvements

*Estimates assume implementing Quick Wins + Critical fixes + dependency cleanup. Actual results vary by device and network.*

| Metric | Current (typical) | After optimizations | Improvement |
|--------|-------------------|---------------------|-------------|
| **Startup (web cold)** | ~3–5 s (debug) / ~1.5–2.5 s (release) | ~1–2 s release | **−30–50%** |
| **Bundle size (web release)** | ~48 MB total / ~4 MB `main.dart.js` | ~46 MB / ~3.7 MB JS | **−5–10% JS** |
| **Project ZIP size** | ~135 MB (with `.dart_tool`) | ~4–5 MB (source only) | **−97%** |
| **Memory (runtime)** | Baseline + timer leaks on order tracking | Fix dispose | **−5–15 MB** over long sessions |
| **FPS (animations)** | ~55–60 on mid devices | Reduce-motion + less stagger | **+5–10 FPS** on low-end |
| **Build time (clean)** | ~60–120 s web release | Remove unused deps | **−5–15 s** |
| **Code quality score** | 6.4 | After Sprint 1–3 refactors | **→ 7.5–8.0** |

---

## Security Review Summary (Phase 7)

Full detail: [`PHASE_7_SECURITY_REPORT.md`](PHASE_7_SECURITY_REPORT.md)

| Area | Status |
|------|--------|
| API keys / secrets | ⚠️ Maps placeholder; demo creds in source |
| Firebase | ✅ Not configured (no risk) |
| Authentication | ❌ Mock singleton |
| Authorization | ❌ No guards |
| Input validation | ⚠️ Partial |
| SQL injection | ✅ N/A (no SQL) |
| XSS | ✅ Low (Flutter); add CSP for web |
| CSRF | ✅ N/A (no backend) |
| Local storage | ❌ Plaintext SharedPreferences |
| Secure storage | ❌ Not used |
| Token handling | ❌ None |
| HTTPS | ⚠️ External URLs only |
| Permissions | ⚠️ Android OK; iOS incomplete |
| Logging | ✅ Minimal |
| Privacy / consent | ❌ Weak |
| Medical data | ❌ Unencrypted PHI |

---

## Dependency Review Summary (Phase 8)

Full detail: [`PHASE_8_DEPENDENCY_REPORT.md`](PHASE_8_DEPENDENCY_REPORT.md)

- **Remove:** `open_file`, `geocoding`, `path_provider`
- **Replace:** `google_fonts` → bundled fonts
- **Upgrade later:** `geolocator`, `file_picker`
- **Heaviest:** `google_maps_flutter`, `google_fonts`, `iconsax` font

---

## Build Size Summary (Phase 9)

Full detail: [`PHASE_9_BUILD_SIZE_REPORT.md`](PHASE_9_BUILD_SIZE_REPORT.md)

**Why ~135 MB?** → **129 MB `.dart_tool/`** + 3 MB real project files.

**Never upload:** `.dart_tool/`, `build/` (335 MB wasted).

---

## Step-by-Step Implementation Roadmap

### Phase A — Stabilize & Stop the Bleeding (Week 1)

| Step | Task | Owner |
|------|------|-------|
| A1 | Remove unused packages; `flutter pub get`; verify tests | Dev |
| A2 | Fix checkout atomicity (debit after order success + rollback) | Dev |
| A3 | Add cart `_mutationQueue` (copy wallet pattern) | Dev |
| A4 | Guard reset-password route behind OTP flag | Dev |
| A5 | Wire logout → `clearRegistrationState()` + document PHI wipe plan | Dev |
| A6 | Fix order-tracking timer dispose | Dev |
| A7 | Fix maps placeholder error state | Dev |
| A8 | Delete dead notification stack | Dev |
| A9 | Compress `doctor.png` | Design/Dev |
| A10 | Document: never ZIP `.dart_tool/` or `build/` | Team |

**Exit criteria:** No free checkout, no wallet orphan debits, no unguarded password reset.

---

### Phase B — Security Foundation (Weeks 2–4)

| Step | Task |
|------|------|
| B1 | Stand up auth API (register, login, OTP, refresh token) |
| B2 | Integrate `flutter_secure_storage` for tokens |
| B3 | Add route guards / auth wrapper on all PHI routes |
| B4 | Remove `dev_auth_credentials.dart` from release via `--dart-define` |
| B5 | Scope SharedPreferences keys by user ID |
| B6 | Stop storing medical file bytes in prefs — use encrypted file storage |
| B7 | Add iOS privacy strings; disable Android backup or exclude prefs |
| B8 | Configure release signing + proper application ID |
| B9 | Add tappable Privacy Policy + Terms before health data collection |
| B10 | Replace ui-avatars.com with local/generated avatars |

**Exit criteria:** Unauthenticated users cannot reach PHI screens; tokens in secure storage.

---

### Phase C — Data & Bug Fixes (Weeks 3–5, parallel)

| Step | Task |
|------|------|
| C1 | Persist auth session + bootstrap `initialRoute` from token |
| C2 | Sync profile edits with auth identifiers |
| C3 | Appointments tab refresh + slot booking lock |
| C4 | Fix chat repository interface (no downcast) |
| C5 | Persist notification read state |
| C6 | Fix country selector for web (`dart:io` removal) |
| C7 | Enforce medicine stock at cart/checkout |
| C8 | Prescription Buy All → Rx confirmation dialog |
| C9 | Medical records: honest mobile preview/download or remove false success |

**Exit criteria:** Phase 4 High bugs resolved; no stale tab data on core flows.

---

### Phase D — Code Quality & Architecture (Weeks 5–8)

| Step | Task |
|------|------|
| D1 | Introduce Provider/Riverpod; centralize `_pharmacyDeps()` |
| D2 | Extract `utils/id_generator.dart`; decouple wallet from health |
| D3 | Health async mixin for 6 tracker screens |
| D4 | Split top 5 god-files |
| D5 | Migrate `GoogleFonts.poppins` → `AppTextStyles` + bundled fonts |
| D6 | Unify snackbars → `AppSnackBar` |
| D7 | Add `AppLogger` + replace empty catches |
| D8 | Standardize imports to `package:asaancare/...` |

**Exit criteria:** No file >400 lines; code quality score ≥7.5.

---

### Phase E — Backend Integration (Weeks 6–12)

| Step | Task |
|------|------|
| E1 | Swap `Local*Repository` → API implementations per domain |
| E2 | HTTPS-only client + auth headers on all requests |
| E3 | Real OTP SMS/email provider with rate limits |
| E4 | Payment gateway tokenization (PCI scope reduction) |
| E5 | WebRTC signaling for telehealth |
| E6 | Push notifications (FCM) replacing local dummy store |

**Exit criteria:** End-to-end flows use real APIs; local prefs hold cache only.

---

### Phase F — Polish & Release (Weeks 10–14)

| Step | Task |
|------|------|
| F1 | UI pass on screens scored <7.5 |
| F2 | Accessibility: Semantics, reduce-motion, large text |
| F3 | Desktop/tablet responsive shell |
| F4 | E2E test suite (auth, checkout, records) |
| F5 | `flutter build web --release` + CDN deploy |
| F6 | Play Store / App Store submission with proper signing |
| F7 | Restrict Google Maps API key by platform |
| F8 | Security pen-test + HIPAA gap analysis |

**Exit criteria:** Production readiness score ≥7.5; security Critical/High = 0.

---

## Master Document Index

| Phase | Report | Focus |
|-------|--------|-------|
| 0–1 | [`PHASE_0_1_REPORT.md`](PHASE_0_1_REPORT.md) | Stability + data layer |
| 4 | [`PHASE_4_BUG_AUDIT_REPORT.md`](PHASE_4_BUG_AUDIT_REPORT.md) | Functional bugs (84+) |
| 5 | [`PHASE_5_UI_UX_REPORT.md`](PHASE_5_UI_UX_REPORT.md) | UI scores (7.2/10) |
| 6 | [`PHASE_6_CODE_QUALITY_REPORT.md`](PHASE_6_CODE_QUALITY_REPORT.md) | Refactor targets |
| 7 | [`PHASE_7_SECURITY_REPORT.md`](PHASE_7_SECURITY_REPORT.md) | Security & privacy |
| 8 | [`PHASE_8_DEPENDENCY_REPORT.md`](PHASE_8_DEPENDENCY_REPORT.md) | pubspec audit |
| 9 | [`PHASE_9_BUILD_SIZE_REPORT.md`](PHASE_9_BUILD_SIZE_REPORT.md) | Why ~135 MB |
| **10** | **This document** | Master synthesis + roadmap |

---

## Final Verdict

AsaanCare demonstrates **strong product vision and UI craft** for a healthcare super-app prototype. The repository abstraction layer is the right foundation for a NestJS backend swap. However, **security, checkout correctness, and auth persistence are blocking issues** that make the current build unsuitable for real patients, payments, or app store release.

**Recommended next action:** Execute **Phase A (Week 1)** immediately — checkout fixes, dead code removal, and upload hygiene cost little and prevent the worst functional and sharing problems.

---

*End of Phase 10 — Final Report.*
