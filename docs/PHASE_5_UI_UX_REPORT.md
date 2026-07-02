# AsaanCare Phase 5 — UI/UX Review Report

**Date:** 1 July 2026  
**Scope:** Every user-facing screen (41 screens + `MainShell`)  
**Method:** Source review of theme tokens, shared widgets, screen layouts, states, navigation, and motion  
**Verification:** `dart analyze lib` — 4 info (web maps loader only); `flutter test` — **5/5 pass**

---

## Executive Summary

| Metric | Score |
|--------|-------|
| **Overall app UI/UX** | **7.2 / 10** |
| **Design system maturity** | 7.5 / 10 |
| **Medical application standards** | 6.5 / 10 (B−) |
| **Material Design 3 compliance** | 7.5 / 10 (B) |

AsaanCare reads as a **credible healthcare consumer app prototype**: coherent blue palette, reusable `SectionCard` / `PrimaryButton`, staggered entrances, and smooth page transitions. Gaps are typography inconsistency, accessibility, misleading placeholder UI, tab vs. stack title hierarchy, and no desktop adaptation.

---

## Design System Assessment

| Dimension | Score | Notes |
|-----------|-------|-------|
| Spacing | 7.5/10 | `AppSpacing` tokens used well on newer screens; older screens hardcode `16`, `24`, `300` |
| Typography | 6.5/10 | `AppTextStyles` exists but ~100+ inline `GoogleFonts.poppins()` calls bypass theme |
| Consistency | 7/10 | Shared cards, buttons, Iconsax, AppBar pattern; exceptions in Records and some auth |
| Alignment | 7.5/10 | 20px horizontal padding standard; quick grid tight at large text scale |
| Buttons | 8/10 | `PrimaryButton` with scale press + loading; secondary buttons less standardized |
| Cards | 8/10 | `SectionCard` — white, light-blue border, soft shadow — medical-friendly |
| Colors | 8/10 | Primary `#2563FF`, background `#F5FAFF`, semantic green/warning/danger |
| Icons | 8/10 | Iconsax throughout; category colors on home quick grid |
| Accessibility | 5/10 | Text scaler clamped 0.85–1.3; most tiles lack Semantics; no reduce-motion |
| Touch targets | 7.5/10 | Theme `minTouchTarget: 48`; primary buttons 54px; some chips ~32–40px |
| Loading states | 7/10 | `AppLoading` on health/payments; raw `CircularProgressIndicator` on pharmacy checkout |
| Empty states | 6.5/10 | Plain grey text common; health tools have dedicated empty/error widgets |
| Error states | 6.5/10 | Snackbars + health retry UI; many failures snackbar-only |
| Navigation | 7/10 | IndexedStack keep-alive; inconsistent back on order tracking / auth |
| Animations | 7.5/10 | `StaggeredEntrance`, `ScaleTap`, nav `AnimatedScale` |
| Transitions | 8/10 | 280ms `PageTransitions.smooth`; appointments use `sharedAxis` |
| Micro-interactions | 7.5/10 | Shake validation, cart badge, medicine Taken/Take Now switcher |
| Professional appearance | 7/10 | Startup-quality prototype, not hospital EHR polish |
| Medical standards | 6/10 | Health disclaimers on tools ✓; missing emergency pathway, PHI cues |
| Material Design 3 | 7.5/10 | M3 enabled; missing NavigationBar, dynamic color, empty illustrations |

### Token Reference

| Token file | Purpose |
|------------|---------|
| `lib/theme/app_colors.dart` | Primary, semantic health colors (green, warning, danger) |
| `lib/theme/app_spacing.dart` | xs–xxl, `screenHorizontal: 20`, `cardRadius: 14`, `minTouchTarget: 48` |
| `lib/theme/app_text_styles.dart` | screenTitle, sectionTitle, body, caption, label |
| `lib/theme/app_theme.dart` | Material 3 light theme, inputs, buttons, snackbars, dialogs |
| `lib/widgets/common/section_card.dart` | Standard content card |
| `lib/widgets/buttons/primary_button.dart` | Primary CTA with loading + press scale |
| `lib/utils/page_transitions.dart` | smooth / sharedAxis / fade (280ms) |

---

## Screen Ratings (1–10)

### Auth & Onboarding

| Screen | Score | Strengths | Issues |
|--------|-------|-----------|--------|
| Onboarding | 7.5 | Gradient hero, trust badges, clear CTA | Generic icon hero; mixed padding; back exits app |
| Login | 8.0 | StaggeredEntrance, shake, success overlay | Social auth stub visible |
| Signup | 7.5 | Password strength, date picker | Terms links not tappable; Register enable bug |
| OTP Verify | 7.0 | Pin field, resend timer | No back button; Phone/Email toggle misleading |
| Forgot Password | 7.5 | Phone/Email tabs, auth shell | Email format not validated inline |
| Reset Password | 7.0 | Consistent auth language | Minimal layout |

**Area average: 7.4**

### Main Shell & Home

| Screen | Score | Strengths | Issues |
|--------|-------|-----------|--------|
| MainShell | 8.0 | AnimatedScale tabs, keep-alive, 5 destinations | No PopScope to Home on back |
| Home | 8.5 | Promos, search, quick grid, shimmer, appointment card | Favorite toggle no refresh in search |

**Area average: 8.25**

### Doctors & Appointments

| Screen | Score | Strengths | Issues |
|--------|-------|-----------|--------|
| Find Doctors | 8.0 | Search, chips, shimmer, location sheet | City filter cosmetic |
| Doctor Profile | 8.5 | Hero, stats, schedule calendar | Custom margins; dense scroll |
| Book Appointment | 7.5 | Calendar + slots | Reason/note fields unused |
| My Appointments | 7.5 | TabBar + appointment cards | No pull-to-refresh |
| Appointment Detail | 8.0 | Status chip, join call, cancel dialog | — |
| Hospital Map | 7.0 | Directions/call CTAs | Blank map without API key |

**Area average: 7.8**

### Pharmacy

| Screen | Score | Strengths | Issues |
|--------|-------|-----------|--------|
| Pharmacy | 8.5 | Chips, promo, quick order, cart badge | Search capped at 6 results |
| Medicine Detail | 8.0 | Rx badge, prescription dialog | — |
| Cart | 7.5 | Qty steppers, delivery fee | Hidden orphan line items |
| Checkout | 7.5 | Wallet + payment tiles | Generic spinner loading |
| Order Tracking | 8.0 | Vertical stepper animation | Cancelled state weak; back inconsistent |

**Area average: 7.9**

### Prescriptions

| Screen | Score | Strengths | Issues |
|--------|-------|-----------|--------|
| Prescriptions List | 8.0 | Doctor avatar, diagnosis chip, stagger | Sparse with single seed Rx |
| Prescription Detail | 8.5 | Tabs, verified stamp, medicine cards, Buy All | Dense mobile layout; PDF stubs |

**Area average: 8.25**

### Payments

| Screen | Score | Strengths | Issues |
|--------|-------|-----------|--------|
| Payments (tab) | 8.5 | Gradient wallet card, pull-to-refresh | — |
| Top Up | 8.0 | Preset chips, success animation | — |
| Add Payment Method | 7.5 | Type chips with icons | Plain form |

**Area average: 8.0**

### Health Tools

| Screen | Score | Strengths | Issues |
|--------|-------|-----------|--------|
| Health Dashboard | 8.0 | Score ring, activities, Take Now reminders | Period tabs → “coming soon” |
| BMI Calculator | 7.5 | `HealthToolScaffold` + disclaimer | — |
| Weight Tracker | 7.5 | History/chart pattern | — |
| Blood Pressure | 7.5 | Color-coded readings | — |
| Blood Sugar | 7.5 | Same pattern | — |
| Water Intake | 7.5 | Glass grid | — |
| Calorie Calculator | 7.0 | Meal logging | Simpler UI |
| Medicine Reminder | 7.5 | Add/edit reminders | Limited time removal |

**Area average: 7.6**

### Profile, Records, Notifications

| Screen | Score | Strengths | Issues |
|--------|-------|-----------|--------|
| Profile | 7.5 | Edit mode, settings tiles, stagger | Fake notification toggle |
| Medical Records | 7.0 | Filter chips, upload FAB | Mobile preview/download gaps |
| Notifications List | 7.5 | Grouped sections, unread dots | “0h ago” timestamps |
| Notification Detail | 7.0 | Type-based CTA | Wrong CTAs for some types |

**Area average: 7.25**

### Consultation

| Screen | Score | Strengths | Issues |
|--------|-------|-----------|--------|
| Pre-Call | 8.0 | Device check, join CTA | Simulated |
| Waiting Room | 7.5 | Countdown, doctor info | Placeholder animation |
| Call | 8.0 | Dark full-screen, controls, timer | Placeholder video |
| Call Summary | 7.5 | Duration display | Basic post-call |
| Chat | 7.5 | Bubble layout | Attachment stub |

**Area average: 7.7**

---

## Score Summary by Feature Area

| Area | UI/UX Score |
|------|-------------|
| Home & Navigation | 8.25 |
| Prescriptions | 8.25 |
| Pharmacy | 7.9 |
| Payments | 8.0 |
| Doctors & Appointments | 7.8 |
| Consultation | 7.7 |
| Health Tools | 7.6 |
| Authentication | 7.4 |
| Profile & Settings | 7.5 |
| Records & Notifications | 7.25 |

**Highest-rated screens:** Home, Pharmacy, Doctor Profile, Prescription Detail, Payments tab (8.5)  
**Lowest-rated screens:** Hospital Map, Medical Records, Calorie Calculator, Reset Password (7.0)  
**No screen scored below 7/10** — design system baseline carries weaker flows.

---

## Medical Application Standards

| Standard | Status |
|----------|--------|
| Calm, trustworthy palette | ✅ |
| Clear clinical data hierarchy (Rx, vitals) | ✅ |
| Medication dose/timing clarity | ✅ |
| Health tool disclaimers | ✅ (`HealthDisclaimer`) |
| Emergency / urgent care pathway | ❌ |
| PHI security visual cues | ⚠️ Partial |
| Accessible text sizing | ⚠️ Clamped scaler |
| Consistent medical terminology | ✅ |
| Non-alarming error presentation | ✅ |

---

## Material Design 3 Compliance

| Guideline | Status |
|-----------|--------|
| ColorScheme.fromSeed | ✅ |
| Rounded shape system (14–27px) | ✅ |
| Typography scale via theme | ⚠️ Partial |
| NavigationBar (M3) | ❌ Uses BottomNavigationBar |
| Floating snackbars | ✅ |
| Themed dialogs / bottom sheets | ✅ |
| Motion / transitions | ✅ |
| Empty state illustrations | ❌ Text-only |

---

## Consistency Issues to Fix

1. Unify tab-root titles (24px) vs inner AppBar titles (18px).
2. Replace hardcoded padding with `AppSpacing` tokens everywhere.
3. Route all typography through `AppTextStyles` / theme — remove inline `GoogleFonts.poppins`.
4. Standardize loading on `AppLoading` (not raw spinners).
5. Reuse `HealthEmptyState` / `HealthErrorState` app-wide.
6. Replace misleading “coming soon” interactive UI with disabled states or hide features.
7. Add `Semantics` to `ScaleTap` and grid tiles; support reduce-motion.
8. Desktop/web: max-width content column (~480–600px) or `NavigationRail` at 840px+.

---

## Top 10 UI/UX Improvements (Priority)

1. Unify typography through theme tokens only  
2. Standardize empty / error / loading components  
3. Fix misleading UI (period tabs, city filter, notification toggle)  
4. Accessibility pass (Semantics + reduce-motion)  
5. Prescription detail: mobile single-column + sticky Order CTA  
6. Consistent search empty states (Home, Find Doctors, Pharmacy)  
7. Hospital map branded placeholder when API key missing  
8. Medical records: honest mobile preview/download messaging  
9. Web/desktop centered layout column  
10. Optional dark mode for evening health monitoring  

---

## Placeholder / Incomplete UI Inventory

| Location | Item |
|----------|------|
| Home | Lab Tests, More hub, voice search |
| Pharmacy | Mic search, partial Rx upload |
| Health | Week/Month/Year trends, calendar |
| Profile | Photo change, language picker |
| Prescriptions | Download PDF, Share, Print |
| Records | Mobile preview/download |
| Consultation | Real video, chat attachments |
| Auth | Social login |
| Various | Promo/notification CTAs → coming soon snackbars |

---

## Files Reviewed

All screens under `lib/screens/` (42 files), plus shared widgets in `lib/widgets/`, theme in `lib/theme/`, transitions in `lib/utils/page_transitions.dart`.

---

## Related Documents

| Document | Contents |
|----------|----------|
| `docs/PHASE_0_1_REPORT.md` | Phase 0 stability + Phase 1 data layer |
| `docs/POLISH_AUDIT_LOG.md` | Earlier polish passes |
| `docs/PRODUCTION_READINESS_AUDIT.md` | Production checklist |

---

*Report generated from Phase 5 UI/UX review. For functional bugs, see Phase 4 bug audit (conversation summary).*
