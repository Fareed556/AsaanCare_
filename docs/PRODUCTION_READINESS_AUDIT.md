# AsaanCare — Production Readiness Audit

**Date:** June 29, 2026  
**Project:** `asaancare` (Flutter patient app)  
**Scope:** 104 Dart files under `lib/` + `test/onboarding_layout_test.dart`  
**Analyzer:** `dart analyze lib` — **0 errors**, 2 info hints  

---

## Table of contents

1. [Executive summary](#executive-summary)
2. [Fixes implemented (Critical & High)](#fixes-implemented-critical--high)
3. [Critical issues](#critical-issues)
4. [High issues](#high-issues)
5. [Medium issues](#medium-issues)
6. [Low issues](#low-issues)
7. [Category scores](#category-scores)
8. [Architecture overview](#architecture-overview)
9. [File-by-file review](#file-by-file-review)
10. [Debug / QA notes](#debug--qa-notes)
11. [Recommended next steps](#recommended-next-steps)
12. [Open decisions](#open-decisions)

---

## Executive summary

AsaanCare is a well-structured Flutter **patient demo** with:

- Clear **repository boundaries** (`BACKEND SWAP` comments for NestJS migration)
- A complete **telemedicine flow** (Book → Join window → Waiting Room → Call → Summary → Home)
- **Local persistence** for health data and (after fixes) medical records
- Consistent **theme** (`AppColors`, Poppins, smooth page transitions)

Before this audit, the main production blockers were:

| Area | Problem |
|------|---------|
| Security | Mock auth; OTP accepted any 6 digits; demo credentials in source |
| Data | Medical records, appointments, chat in-memory only |
| Performance | All 5 main-shell tabs built at startup |
| UX | Promo carousel taps were no-ops |
| Stability | Corrupt SharedPreferences could throw in health toggles |

**Critical and High issues that could be fixed without changing UI or branding have been implemented.** Backend-dependent items (real auth, WebRTC, SMS OTP) remain documented below.

---

## Fixes implemented (Critical & High)

| Fix | Severity | Files changed |
|-----|----------|---------------|
| OTP validated against issued code (`123456` in debug; random in release) | Critical / High | `lib/services/auth_service.dart`, `lib/screens/auth/otp_verify_screen.dart`, `lib/screens/auth/forgot_password_screen.dart` |
| Demo login credentials restricted to `kDebugMode` only | Critical | `lib/services/auth_service.dart`, `lib/config/dev_auth_credentials.dart` |
| Demo credentials extracted to dedicated config file | Critical | `lib/config/dev_auth_credentials.dart` |
| Medical records persisted via `shared_preferences` | High | `lib/repositories/local_records_repository.dart`, `lib/utils/medical_record_codec.dart` (new) |
| Safe JSON parsing in `toggleMedicineTaken` / `setActivityDuration` | High | `lib/repositories/local_health_repository.dart` |
| Lazy tab building — only visited tabs are built | High | `lib/screens/main_shell.dart` |
| `debugPrint` guarded with `kDebugMode` | High | `lib/screens/doctors/find_doctors_screen.dart` |
| Promo carousel card + CTA taps → `showComingSoonSnackBar` | High | `lib/widgets/home/promo_carousel.dart` |
| Logout does **not** clear registration (re-login preserved) | High (regression avoided) | `lib/screens/profile/profile_screen.dart` |

---

## Critical issues

| ID | Issue | Location | Status |
|----|-------|----------|--------|
| **C1** | No real authentication backend — login/signup use `Future.delayed` + in-memory `AuthService` | `login_screen.dart`, `signup_screen.dart`, `auth_service.dart` | **Open** — needs NestJS/API |
| **C2** | Passwords held in plaintext in memory | `auth_service.dart` | **Open** — needs secure token storage (e.g. flutter_secure_storage) |
| **C3** | Demo credentials in source (`fareed@gmail.com` / `ahmed@2`) | `config/dev_auth_credentials.dart` | **Mitigated** — login only works in debug builds |
| **C4** | OTP has no SMS/email delivery — debug uses fixed `123456`; release generates random code with no delivery channel | `auth_service.dart` | **Mitigated** — wrong codes rejected; full fix needs backend |
| **C5** | No WebRTC/signaling — call flow is simulated | `call_screen.dart`, `waiting_room_screen.dart` | **Open** — by design for demo |
| **C6** | Medical record file bytes stored in SharedPreferences — can hit size limits on large uploads | `local_records_repository.dart` | **Partial** — metadata + uploads persisted; production needs file storage (S3/local path) |

---

## High issues

| ID | Issue | Location | Status |
|----|-------|----------|--------|
| **H1** | OTP accepted any 6 digits | `otp_verify_screen.dart` | **Fixed** |
| **H2** | Medical records lost on app restart | `local_records_repository.dart` | **Fixed** |
| **H3** | `IndexedStack` built all 5 tabs at startup (Health hit prefs immediately) | `main_shell.dart` | **Fixed** |
| **H4** | `debugPrint` in production code path | `find_doctors_screen.dart` | **Fixed** |
| **H5** | Corrupt prefs could throw in `toggleMedicineTaken` / `setActivityDuration` | `local_health_repository.dart` | **Fixed** |
| **H6** | Promo carousel taps were no-ops | `promo_carousel.dart` | **Fixed** |
| **H7** | Appointments in-memory only — bookings lost on restart | `dummy_appointments.dart`, `local_appointments_repository.dart` | **Open** |
| **H8** | Chat messages in-memory only | `local_chat_repository.dart` | **Open** |
| **H9** | New `LocalRecordsRepository()` instantiated per route — works with prefs but no DI/singleton | `app_routes.dart`, `health_dashboard_screen.dart` | **Open** (architecture) |
| **H10** | Google Maps API key not configured | `maps_service.dart`, platform configs | **Open** |
| **H11** | No global error / crash reporting | `main.dart` | **Open** |
| **H12** | Social auth buttons non-functional | `social_auth_section.dart` | **Open** |

---

## Medium issues

| ID | Issue | Location |
|----|-------|----------|
| **M1** | No `Semantics` / `tooltip` on most icon-only controls | App-wide (only `medical_records_screen.dart` has Semantics) |
| **M2** | `MaterialApp` lacks text-scale clamping for large accessibility fonts | `main.dart`, `app_theme.dart` |
| **M3** | Inconsistent color literals — `recordRed` (#E53935) vs `AppColors.danger` (#EF4444) | `dummy_records.dart`, `medical_records_screen.dart` |
| **M4** | Duplicate route-level repository instantiation | `app_routes.dart` |
| **M5** | `GoogleFonts.poppins()` called inline everywhere vs `AppTextStyles` | Most screens |
| **M6** | `catch (_)` swallows errors without logging | `login_screen.dart`, `signup_screen.dart`, `health_dashboard_screen.dart`, `local_health_repository.dart`, `location_service.dart`, `notification_store.dart`, `book_appointment_screen.dart`, `auth_success_overlay.dart`, `dummy_doctors.dart`, `dummy_appointments.dart` |
| **M7** | Mobile medical record preview/download not implemented | `medical_records_screen.dart`, `web_file_helper_stub.dart` |
| **M8** | Notification store in-memory | `notification_store.dart` |
| **M9** | Schedule data static only | `local_schedule_repository.dart`, `dummy_doctors.dart` |
| **M10** | `profile_screen` default email hardcoded to test account | `profile_screen.dart` |
| **M11** | `otpVerify` route falls back to empty phone/email on bad args | `app_routes.dart` (lines 187–190) |
| **M12** | No input debouncing on doctor search | `find_doctors_screen.dart`, `app_search_bar.dart` |
| **M13** | `file_picker` loads full file into memory (`withData: true`) | `medical_records_screen.dart` |
| **M14** | Payments tab is placeholder with no dedicated route | `main_shell.dart` |
| **M15** | Terms of Service / Privacy Policy links are TODO | `signup_screen.dart` |

---

## Low issues

| ID | Issue | Location |
|----|-------|----------|
| **L1** | `prefer_initializing_formals` lint | `local_health_repository.dart`, `local_records_repository.dart` |
| **L2** | `use_null_aware_elements` lint | `health_tool_widgets.dart` |
| **L3** | Minor animation / padding duplication across health screens | `screens/health/*` |
| **L4** | `PatientProfile` constants underused in some flows | `constants/patient_profile.dart` |
| **L5** | `notification_model.dart` vs `app_notification.dart` naming overlap | `models/` |
| **L6** | Filter bottom sheet TODO | `find_doctors_screen.dart` |
| **L7** | Language picker TODO | `profile_screen.dart` |
| **L8** | Health history calendar TODO | `health_dashboard_screen.dart` |
| **L9** | Quick access hub TODO | `home_screen.dart` |
| **L10** | Profile photo `image_picker` TODO | `profile_screen.dart` |

---

## Category scores

| Category | Grade | Notes |
|----------|-------|-------|
| **Architecture** | B | Repository pattern + swap comments; missing DI/service locator |
| **Performance** | B+ | Lazy tabs, image cache hints; large uploads held in memory |
| **Maintainability** | B | Central colors/routes; inline styles and TODOs remain |
| **Accessibility** | C | Minimal Semantics; no text-scale strategy |
| **Responsiveness** | B+ | ScrollViews, tuned grids; maps need API key |
| **State management** | B− | `setState` + singletons; no Riverpod/Bloc |
| **Navigation** | A− | Clear consultation flow; `ConsultationNavigation.exitToHome()` correct |
| **Error handling** | B− | Health dashboard has retry UI; many silent catches elsewhere |
| **Security** | D+ (demo) | Mock auth mitigated; needs real backend for production |
| **UI consistency** | B+ | Poppins + `AppColors`; minor color drift (`recordRed`) |

---

## Architecture overview

### Routes (`lib/routes/app_routes.dart`)

| Route | Screen | Notes |
|-------|--------|-------|
| `/onboarding` | Onboarding | Entry point (`main.dart`) |
| `/login` | Login | Only screen using `pushReplacementNamed(/home)` |
| `/signup` | Signup | → OTP verify |
| `/otp-verify` | OTP | Validates issued code |
| `/forgot-password` | Forgot password | → OTP → reset |
| `/reset-password` | Reset password | Updates in-memory password |
| `/home` | MainShell | Bottom nav (5 tabs) |
| `/find-doctors` | Find doctors | Search + filter |
| `/doctor-profile` | Doctor profile | Requires `Doctor` arg |
| `/book-appointment` | Book appointment | Requires `Doctor` arg |
| `/medical-records` | Medical records | Own `LocalRecordsRepository` |
| `/appointment-detail` | Appointment detail | Requires `Appointment` arg |
| `/notifications` | Notifications list | |
| `/notification-detail` | Notification detail | Requires `String` id |
| `/hospital-map` | Hospital map | Requires `Doctor` arg |
| `/pre-call` | Pre-call checks | `ConsultationSessionArgs` |
| `/waiting-room` | Waiting room | Simulated doctor join |
| `/call` | Call | Placeholder video |
| `/call-summary` | Call summary | Map args: appointment + duration |
| `/chat` | Chat | `LocalChatRepository` per route |

### Main shell tabs

| Index | Tab | Widget |
|-------|-----|--------|
| 0 | Home | `HomeScreen` |
| 1 | Appointments | `MyAppointmentsScreen` |
| 2 | Health | `HealthDashboardScreen` |
| 3 | Payments | Placeholder ("Coming soon") |
| 4 | Profile | `ProfileScreen` |

### Repositories

| Repository | Implementation | Persistence |
|------------|----------------|-------------|
| `HealthRepository` | `LocalHealthRepository` | SharedPreferences (JSON) |
| `RecordsRepository` | `LocalRecordsRepository` | SharedPreferences (JSON + base64 bytes) |
| `AppointmentsRepository` | `LocalAppointmentsRepository` | In-memory (`dummy_appointments.dart`) |
| `ChatRepository` | `LocalChatRepository` | In-memory |
| `ScheduleRepository` | `LocalScheduleRepository` | Static data |

### Consultation exit

`lib/utils/consultation_navigation.dart` — `exitToHome()` uses `popUntil` to `/home` without touching login/onboarding beneath the stack.

### Telemedicine flow

See also: [`docs/TELEMEDICINE_FLOW.md`](TELEMEDICINE_FLOW.md)

```
Book Appointment → Appointment Detail → Join (window gating)
  → Pre-call → Waiting Room → Call → Call Summary → Home
```

---

## File-by-file review

### Entry & routing (3 files)

| File | Findings |
|------|----------|
| `lib/main.dart` | Minimal bootstrap. No `FlutterError.onError`, no state restoration. **M2, H11** |
| `lib/routes/app_routes.dart` | Centralized routes with typed args. Repos instantiated per navigation. **M4, H9, M11** |
| `lib/screens/main_shell.dart` | Lazy tab building implemented. Payments placeholder. **M14** (H3 fixed) |

### Config & constants (2 files)

| File | Findings |
|------|----------|
| `lib/config/dev_auth_credentials.dart` | Demo creds isolated. Remove before production. **C3** |
| `lib/constants/patient_profile.dart` | Static demo patient profile. **L4** |

### Theme & design system (4 files)

| File | Findings |
|------|----------|
| `lib/theme/app_colors.dart` | Central palette — primary, danger, warning, etc. |
| `lib/theme/app_theme.dart` | Basic Material 3 theme. No component-level themes. **M2** |
| `lib/theme/app_spacing.dart` | Spacing tokens — underused vs inline padding. **L3** |
| `lib/theme/app_text_styles.dart` | Text styles — underused vs inline `GoogleFonts`. **M5** |

### Models (11 files)

| File | Findings |
|------|----------|
| `lib/models/appointment.dart` | Rich model: `scheduledDateTime`, `consultationType`, `missed` status |
| `lib/models/chat_message.dart` | Simple message model; no serialization |
| `lib/models/consultation_option.dart` | Clinic / video / audio / chat options |
| `lib/models/doctor.dart` | Comprehensive doctor model |
| `lib/models/doctor_schedule.dart` | Schedule slots for booking calendar |
| `lib/models/health_data.dart` | JSON round-trip for all health entities |
| `lib/models/medical_record.dart` | UI-coupled (`IconData`, `Color`); codec handles persistence |
| `lib/models/notification_model.dart` | Legacy naming. **L5** |
| `lib/models/app_notification.dart` | Active notification model |
| `lib/models/promo.dart` | Promo carousel data model |
| `lib/models/consultation_option.dart` | Consultation type labels/icons |

### Data / seed (5 files)

| File | Findings |
|------|----------|
| `lib/data/dummy_appointments.dart` | In-memory list; mutations not persisted. **H7** |
| `lib/data/dummy_doctors.dart` | Large static catalog; try/catch on lookup. **M6** |
| `lib/data/dummy_notifications.dart` | Static notification seed |
| `lib/data/dummy_promos.dart` | Static promo seed |
| `lib/data/dummy_records.dart` | Seed records + type styling helpers. `recordRed` (#E53935) vs `AppColors.danger` (#EF4444). **M3** |

### Repositories (10 files)

| File | Findings |
|------|----------|
| `lib/repositories/appointments_repository.dart` | Interface with BACKEND SWAP comment |
| `lib/repositories/local_appointments_repository.dart` | Delegates to in-memory data. **H7** |
| `lib/repositories/chat_repository.dart` | Interface |
| `lib/repositories/local_chat_repository.dart` | In-memory messages. **H8** |
| `lib/repositories/health_repository.dart` | Broad interface; well-factored |
| `lib/repositories/local_health_repository.dart` | SharedPreferences + safe parsing. **L1** (H5 fixed) |
| `lib/repositories/records_repository.dart` | Interface |
| `lib/repositories/local_records_repository.dart` | Now persisted via prefs. **C6 partial** (H2 fixed) |
| `lib/repositories/schedule_repository.dart` | Interface |
| `lib/repositories/local_schedule_repository.dart` | Static schedule data. **M9** |

### Services (5 files)

| File | Findings |
|------|----------|
| `lib/services/auth_service.dart` | OTP issue/verify; debug-only test login. **C1, C2, C4** (mitigated) |
| `lib/services/location_service.dart` | Geolocator + permissions; silent catch. **M6** |
| `lib/services/maps_service.dart` | Haversine distance only; API key docs. **H10** |
| `lib/services/notification_service.dart` | Local notifications wrapper |
| `lib/services/notification_store.dart` | In-memory store. **M8** |

### Utils (11 files)

| File | Findings |
|------|----------|
| `lib/utils/app_feedback.dart` | Central snackbars (`showComingSoonSnackBar`, etc.) |
| `lib/utils/appointment_join_utils.dart` | Join-window time gating logic |
| `lib/utils/consultation_navigation.dart` | `exitToHome()` via `popUntil(/home)` |
| `lib/utils/health_reading_utils.dart` | BMI, BP, blood sugar reading helpers |
| `lib/utils/image_cache_hints.dart` | DPR-aware `cacheWidth` / `cacheHeight` |
| `lib/utils/medical_record_codec.dart` | **New** — JSON codec for medical records |
| `lib/utils/page_transitions.dart` | Smooth route transitions |
| `lib/utils/web_file_helper.dart` | Conditional export (web vs stub) |
| `lib/utils/web_file_helper_stub.dart` | Mobile stub — preview/download TODO. **M7** |
| `lib/utils/web_file_helper_web.dart` | Web download/preview implementation |

### Auth screens (5 files)

| File | Findings |
|------|----------|
| `lib/screens/auth/login_screen.dart` | Mock `Future.delayed` login. **C1** |
| `lib/screens/auth/signup_screen.dart` | Good validation; mock registration. **C1, M15** |
| `lib/screens/auth/otp_verify_screen.dart` | Validates OTP; resend re-issues code. **H1 fixed** |
| `lib/screens/auth/forgot_password_screen.dart` | Issues OTP before navigation |
| `lib/screens/auth/reset_password_screen.dart` | Updates in-memory password only. **C2** |

### Onboarding (1 file)

| File | Findings |
|------|----------|
| `lib/screens/onboarding/onboarding_screen.dart` | Clean pager; responsive layout |

### Home (1 file)

| File | Findings |
|------|----------|
| `lib/screens/home/home_screen.dart` | Quick Access grid (`childAspectRatio: 0.78`), appointment card taps, image cache hints. **L9** |

### Doctors (4 files)

| File | Findings |
|------|----------|
| `lib/screens/doctors/find_doctors_screen.dart` | Search/filter; `debugPrint` guarded. **L6** |
| `lib/screens/doctors/doctor_profile_screen.dart` | Hero image caching; consultation options |
| `lib/screens/doctors/book_appointment_screen.dart` | Mock booking API. **C1, H7** |
| `lib/screens/doctors/hospital_map_screen.dart` | Map without configured API key. **H10** |

### Appointments (2 files)

| File | Findings |
|------|----------|
| `lib/screens/appointments/my_appointments_screen.dart` | Appointment list + navigation |
| `lib/screens/appointments/appointment_detail_screen.dart` | Join flow entry; `mounted` checks |

### Consultation (6 files)

| File | Findings |
|------|----------|
| `lib/screens/consultation/pre_call_screen.dart` | Device check UI before call |
| `lib/screens/consultation/waiting_room_screen.dart` | Simulated 4s doctor join timer. **C5** |
| `lib/screens/consultation/call_screen.dart` | Placeholder video views. **C5** |
| `lib/screens/consultation/call_summary_screen.dart` | Post-call summary; exits via `ConsultationNavigation` |
| `lib/screens/consultation/chat_screen.dart` | Simulated doctor replies (2s timer). **H8** |

### Health (9 files)

| File | Findings |
|------|----------|
| `lib/screens/health/health_dashboard_screen.dart` | Loading/error/retry UI; staggered animations; safe JSON parsing |
| `lib/screens/health/bmi_calculator_screen.dart` | BMI form + history |
| `lib/screens/health/calorie_calculator_screen.dart` | Daily calorie target + log |
| `lib/screens/health/water_intake_screen.dart` | Water goal tracking |
| `lib/screens/health/weight_tracker_screen.dart` | CustomPainter weight trend chart |
| `lib/screens/health/blood_sugar_tracker_screen.dart` | Blood sugar reading log |
| `lib/screens/health/blood_pressure_tracker_screen.dart` | Blood pressure reading log |
| `lib/screens/health/medicine_reminder_screen.dart` | Reminders + "Take Now" toggle |
| `lib/screens/health/health_tool_widgets.dart` | Shared health UI widgets. **L2** |

### Records (1 file)

| File | Findings |
|------|----------|
| `lib/screens/records/medical_records_screen.dart` | Upload/filter/preview; mobile preview TODO. **M7, M13** |

### Notifications (2 files)

| File | Findings |
|------|----------|
| `lib/screens/notifications/notifications_screen.dart` | Notifications list |
| `lib/screens/notifications/notification_detail_screen.dart` | Detail + deep link navigation |

### Profile (1 file)

| File | Findings |
|------|----------|
| `lib/screens/profile/profile_screen.dart` | Logout preserves registration; default test email. **M10** |

### Widgets — auth (4 files)

| File | Findings |
|------|----------|
| `lib/widgets/auth/auth_header.dart` | Consistent auth screen header |
| `lib/widgets/auth/social_auth_section.dart` | Non-functional social buttons. **H12** |
| `lib/widgets/auth/shield_illustration.dart` | Decorative illustration |
| `lib/widgets/auth_success_overlay.dart` | Loading overlay; `mounted` safe |

### Widgets — buttons & inputs (2 files)

| File | Findings |
|------|----------|
| `lib/widgets/buttons/primary_button.dart` | Reusable primary CTA |
| `lib/widgets/inputs/auth_text_field.dart` | Styled auth text fields |

### Widgets — cards (3 files)

| File | Findings |
|------|----------|
| `lib/widgets/cards/appointment_card.dart` | Separate tap targets: card body vs Join button |
| `lib/widgets/cards/trust_badges_card.dart` | Home trust badges section |
| `lib/widgets/home/promo_carousel.dart` | Carousel with coming-soon taps. **H6 fixed** |

### Widgets — common (8 files)

| File | Findings |
|------|----------|
| `lib/widgets/common/app_search_bar.dart` | Search bar widget |
| `lib/widgets/common/doctor_avatar.dart` | Cached circular avatars |
| `lib/widgets/common/doctor_hero_image.dart` | Hero image with cache hints |
| `lib/widgets/common/filter_chip_bar.dart` | Horizontal filter chips |
| `lib/widgets/common/scale_tap.dart` | Press-scale tap animation |
| `lib/widgets/common/section_card.dart` | Health dashboard section wrapper |
| `lib/widgets/animations/staggered_entrance.dart` | Staggered list entrance animation |
| `lib/widgets/profile_stats_row.dart` | Profile statistics row |

### Widgets — doctors (4 files)

| File | Findings |
|------|----------|
| `lib/widgets/doctors/availability_chip.dart` | Uses `AppColors` |
| `lib/widgets/doctors/doctor_list_card.dart` | Doctor list item card |
| `lib/widgets/doctors/doctor_mini_card.dart` | Compact doctor card |
| `lib/widgets/doctors/schedule_calendar.dart` | Booking date calendar grid |

### Widgets — appointments & consultation (2 files)

| File | Findings |
|------|----------|
| `lib/widgets/appointments/appointment_status_chip.dart` | Status chip with theme colors |
| `lib/widgets/consultation/join_call_button.dart` | Join-window gating + navigation |

### Widgets — notifications & pickers (2 files)

| File | Findings |
|------|----------|
| `lib/widgets/notifications/notifications_sheet.dart` | Notifications bottom sheet |
| `lib/widgets/pickers/smooth_date_picker.dart` | Custom smooth date picker |

### Test (1 file, outside `lib/`)

| File | Findings |
|------|----------|
| `test/onboarding_layout_test.dart` | Layout smoke test only; no integration tests |

---

## Debug / QA notes

### OTP (local development)

After signup or forgot-password, use **`123456`** in **debug builds**. Wrong codes are rejected.

In **release builds**, a random OTP is generated but not delivered (SMS/email API required).

### Demo login (debug only)

| Field | Value |
|-------|-------|
| Email | `fareed@gmail.com` |
| Password | `ahmed@2` |

Works only when `kDebugMode == true`.

### Registered user flow

1. Sign up → OTP verify (`123456`) → login screen  
2. Log in with registered phone/email + password  
3. Logout → registration state **preserved** (can log in again)

### Analyzer info hints (non-blocking)

```
lib/repositories/local_health_repository.dart:15 — prefer_initializing_formals
lib/screens/health/health_tool_widgets.dart:120 — use_null_aware_elements
```

---

## Recommended next steps

### Priority 1 — Before production release

- [ ] Replace mock auth with NestJS API + JWT/refresh tokens
- [ ] Integrate SMS/email OTP provider
- [ ] Remove `dev_auth_credentials.dart` from release builds (or use `--dart-define`)
- [ ] Add `flutter_secure_storage` for tokens
- [ ] Configure Google Maps API key (web, Android, iOS)
- [ ] Add crash reporting (`FlutterError.onError` + Sentry/Firebase Crashlytics)

### Priority 2 — Data persistence

- [ ] Persist appointments (`shared_preferences` or API)
- [ ] Persist chat messages
- [ ] Move large medical files to `path_provider` / cloud storage (not SharedPreferences)

### Priority 3 — Quality & accessibility

- [ ] Add `Semantics` + `tooltip` on icon-only buttons
- [ ] Clamp text scale in `MaterialApp.builder`
- [ ] Unify `recordRed` vs `AppColors.danger` (see open decision)
- [ ] Adopt `AppTextStyles` consistently
- [ ] Repository DI (single instances via `Provider` or `get_it`)

### Priority 4 — Feature completion

- [ ] Terms of Service / Privacy Policy screens
- [ ] Social auth (Google/Apple)
- [ ] WebRTC for real video calls
- [ ] Mobile medical record preview/download
- [ ] Payments tab

---

## Open decisions

| Decision | Options | Current state |
|----------|---------|---------------|
| **Record red color** | Keep `recordRed` (#E53935) or unify to `AppColors.danger` (#EF4444) | Two reds in use — **awaiting product decision** |
| **State management** | Stay on `setState` vs adopt Riverpod/Bloc | `setState` + singletons |
| **Backend timeline** | When to swap local repos for API repos | `BACKEND SWAP` comments in place |

---

*Generated from production readiness audit — June 2026. Re-run `dart analyze lib` and update this document after major changes.*
