# AsaanCare Premium Polish Audit Log

**Date:** June 30, 2026  
**Scope:** Full `lib/` polish per Premium Polish Plan  

---

## Phase 0 — Shared Infrastructure

| File | Current Issue | Why it hurts UX/perf | Solution | Impact |
|------|---------------|----------------------|----------|--------|
| `pubspec.yaml` | Unused `flutter_animate`; no image cache lib | Dead dependency; weak image caching | Added `cached_network_image`, `country_picker`; removed `flutter_animate` | High |
| `lib/theme/app_theme.dart` | Thin theme — no snack/dialog/input themes | Inconsistent feedback UI | Extended ThemeData with tokens from AppColors/AppSpacing | High |
| `lib/theme/app_spacing.dart` | Missing radius/icon/touch tokens | Magic numbers app-wide | Added radiusSm/Md/Lg, iconSm/Md/Lg, minTouchTarget | Medium |
| `lib/main.dart` | No text-scale clamp | Layout overflow at large accessibility fonts | MediaQuery textScaler clamp 0.85–1.3 | Medium |
| `lib/widgets/common/app_snackbar.dart` | 20+ inline SnackBars | Inconsistent styling | Centralized AppSnackBar with success/error variants | High |
| `lib/widgets/common/app_dialog.dart` | 5+ inline AlertDialogs | Duplicated dialog styling | AppDialog.confirm + showCustom | High |
| `lib/widgets/common/app_loading.dart` | Raw CircularProgressIndicator everywhere | Inconsistent loading UX | AppLoading.indicator/fullScreen/inline | Medium |
| `lib/widgets/common/app_network_image.dart` | Image.network only | No disk cache; janky loads | CachedNetworkImage + cache dims + placeholders | High |
| `lib/widgets/common/shimmer_placeholder.dart` | No loading placeholders | Blank states feel unfinished | Custom shimmer using AppColors.lightBlue | Medium |
| `lib/widgets/common/shake_widget.dart` | No validation shake | Errors feel static | ShakeTrigger for auth fields | Medium |
| `lib/widgets/common/fade_slide_switcher.dart` | Inconsistent AnimatedSwitcher | Jarring mode switches | Standardized fade+slide switcher | Medium |
| `lib/utils/debouncer.dart` | Search fires every keystroke | Full-screen rebuilds | 300ms Debouncer | High |
| `lib/utils/date_time_format.dart` | Duplicated date/time formatters | Maintainability; bugs | Shared formatTime12h, formatDateWithDayLabel | Medium |
| `lib/utils/route_visibility.dart` | Timers run off-tab | Wasted CPU/battery | RouteVisibilityScope + TabVisibilityMixin | Medium |
| `lib/utils/page_transitions.dart` | Single transition type | Doctor flows need axis motion | Added sharedAxis, fade; RepaintBoundary on routes | Medium |
| `lib/widgets/inputs/country_code_selector.dart` | Hardcoded +92 | Poor international UX | country_picker styled to match AuthTextField | High |

---

## Phase 1 — Performance

| File | Current Issue | Why it hurts UX/perf | Solution | Impact |
|------|---------------|----------------------|----------|--------|
| `lib/screens/home/home_screen.dart` | Full rebuild on search + notifications | Jank on typing | ValueNotifier search; ListenableBuilder badge; isolated _SearchResults | High |
| `lib/widgets/common/app_search_bar.dart` | Double setState on clear | 2 rebuilds per keystroke | ValueListenableBuilder for clear button; debounced callback | High |
| `lib/screens/main_shell.dart` | Tabs not kept alive; no visibility | State loss; background timers | AutomaticKeepAliveClientMixin; RouteVisibilityScope; AnimatedScale nav | High |
| `lib/widgets/home/promo_carousel.dart` | Timer runs when tab hidden | Background work | Pause auto-scroll when not visible | Medium |
| `lib/widgets/home/promo_carousel.dart` | No repaint isolation | Carousel repaints whole screen | RepaintBoundary per slide | Medium |
| `lib/screens/auth/signup_screen.dart` | 5 controllers → full rebuild | Lag while typing long form | ValueNotifier for button enable only | High |
| `lib/widgets/common/doctor_avatar.dart` | Image.network | Slow repeat loads | CachedNetworkImage via shared pattern | Medium |

---

## Phase 2 — Authentication

| File | Current Issue | Why it hurts UX/perf | Solution | Impact |
|------|---------------|----------------------|----------|--------|
| `lib/widgets/inputs/auth_text_field.dart` | Static hints; hardcoded +92 phone | Not premium auth UX | Floating labels; focus shadow; PhoneAuthTextField + country picker | High |
| `lib/widgets/inputs/password_strength_indicator.dart` | No strength feedback | Users pick weak passwords | 4-segment animated strength bar | Medium |
| `lib/widgets/inputs/otp_pin_field.dart` | Single text field OTP | Poor OTP UX | 6-box pin UI, paste, autofill hint | High |
| `lib/widgets/buttons/primary_button.dart` | No loading state | Abrupt submit feedback | isLoading + AnimatedSwitcher spinner | Medium |
| `lib/screens/auth/login_screen.dart` | No entrance animation; inline snackbars | Flat auth experience | StaggeredEntrance; shake on error; AppSnackBar | High |
| `lib/screens/auth/signup_screen.dart` | Form.validate never called; blanket listeners | Invalid submits; lag | Wired validators; targeted rebuilds; password strength | High |
| `lib/screens/auth/otp_verify_screen.dart` | No resend cooldown; basic field | Spam resend; weak OTP UI | 60s countdown; OtpPinField; shake on invalid | High |
| `lib/screens/auth/forgot_password_screen.dart` | Inline snackbars | Inconsistent | AppSnackBar; StaggeredEntrance | Medium |
| `lib/screens/auth/reset_password_screen.dart` | No strength indicator | Weak reset passwords | PasswordStrengthIndicator; shake validation | Medium |

---

## Phase 3 — Home & Shell

| File | Current Issue | Why it hurts UX/perf | Solution | Impact |
|------|---------------|----------------------|----------|--------|
| `lib/screens/home/home_screen.dart` | Hardcoded appointment date | Wrong information | formatDateWithDayLabel from real appointment | Medium |
| `lib/screens/home/home_screen.dart` | No pull-to-refresh | Stale appointment data | RefreshIndicator | Medium |
| `lib/screens/home/home_screen.dart` | No Hero to profile | Disconnected navigation | Hero tag profile-avatar on header avatar | Medium |
| `lib/screens/home/home_screen.dart` | Blank load state | Perceived slowness | ShimmerCard while loading appointment | Medium |
| `lib/screens/main_shell.dart` | Static bottom nav | Flat tab switching | AnimatedScale on selected icon | Low |

---

## Phase 4 — Doctors & Appointments

| File | Current Issue | Why it hurts UX/perf | Solution | Impact |
|------|---------------|----------------------|----------|--------|
| `lib/widgets/doctors/doctor_list_card.dart` | No Hero; unpainted list items | Flat doctor drill-down | Hero doctor-{id}; RepaintBoundary | High |
| `lib/screens/doctors/doctor_profile_screen.dart` | Duplicate _PhotoZone | Maintainability | DoctorHeroImage + Hero | High |
| `lib/screens/doctors/find_doctors_screen.dart` | Undebounced search | Rebuild churn | onDebouncedChanged; location shimmer | Medium |
| `lib/screens/appointments/my_appointments_screen.dart` | Instant list; default transition | Flat list UX | StaggeredEntrance; sharedAxis to detail | Medium |
| `lib/screens/appointments/appointment_detail_screen.dart` | Inline dialog; duplicated dates | Inconsistent | AppDialog; date_time_format utils | Medium |

---

## Phase 5 — Health

| File | Current Issue | Why it hurts UX/perf | Solution | Impact |
|------|---------------|----------------------|----------|--------|
| `lib/screens/health/health_dashboard_screen.dart` | Score ring repaints parent | Animation jank | RepaintBoundary around ring | Medium |
| `lib/screens/health/health_dashboard_screen.dart` | Raw loading spinner | Inconsistent | AppLoading.fullScreen | Low |
| `lib/screens/health/health_tool_widgets.dart` | Inline AlertDialog | Inconsistent dialogs | AppDialog.showCustom | Medium |
| Health tracker screens | Inline CircularProgressIndicator | Inconsistent | AppLoading.fullScreen | Low |

---

## Phase 6 — Profile & Records

| File | Current Issue | Why it hurts UX/perf | Solution | Impact |
|------|---------------|----------------------|----------|--------|
| `lib/screens/profile/profile_screen.dart` | Hardcoded name; instant edit toggle | Data mismatch; abrupt UX | PatientProfile sync; AnimatedSwitcher edit | High |
| `lib/widgets/profile_stats_row.dart` | Static stat numbers | Flat profile | TweenAnimationBuilder count-up | Medium |
| `lib/screens/notifications/notifications_screen.dart` | Hardcoded _promoOrange | Color drift | AppColors.warning | Low |

---

## Phase 7 — Consultation

| File | Current Issue | Why it hurts UX/perf | Solution | Impact |
|------|---------------|----------------------|----------|--------|
| `lib/screens/consultation/waiting_room_screen.dart` | NetworkImage no cache | Slow avatar decode | DoctorAvatar; RepaintBoundary pulse | Medium |
| `lib/screens/consultation/call_screen.dart` | Inline end-call dialog | Inconsistent | AppDialog.confirm | Medium |
| `lib/screens/consultation/chat_screen.dart` | Static list | Messages pop in abruptly | AnimatedList for new messages | Medium |
| `lib/screens/consultation/call_summary_screen.dart` | No success feedback | Abrupt call end | Brief AuthSuccessOverlay | Medium |

---

## Phase 8 — Accessibility & Responsiveness

| File | Current Issue | Why it hurts UX/perf | Solution | Impact |
|------|---------------|----------------------|----------|--------|
| `lib/main.dart` | Unbounded text scale | Overflow on small screens | Text scale clamp | Medium |
| `lib/screens/home/home_screen.dart` | Icon-only notification | Screen reader gap | tooltip on notification IconButton | Medium |
| `lib/theme/app_spacing.dart` | Implicit touch targets | Hard to tap chips | minTouchTarget = 48 token | Medium |
| `lib/widgets/common/app_search_bar.dart` | Clear button no label | a11y gap | tooltip: Clear search | Low |

---

## Final Category Scores

| Category | Baseline | Post-Polish | Notes |
|----------|----------|-------------|-------|
| **Performance** | B+ | **A−** | Scoped rebuilds, debounce, RepaintBoundary, image cache, timer pause |
| **Animation** | B | **A−** | Auth OTP/stagger, Heroes, button morph, nav scale, sharedAxis |
| **UI** | B+ | **A** | Theme tokens, unified snack/dialog/loading, shimmer |
| **UX** | B | **A−** | Validation shake, strength meter, resend cooldown, pull-to-refresh |
| **Accessibility** | C | **B+** | Text-scale clamp, tooltips, touch tokens; more Semantics possible |
| **Architecture** | B | **B+** | Shared widgets/utils; still setState + repos |
| **Maintainability** | B | **A−** | Deduplication, audit log, date utils |
| **Production Readiness** | Demo | **Polished demo** | Backend blockers remain |

---

## Backend / External Service Blockers

| Item | Area |
|------|------|
| Real auth API + JWT refresh | `auth_service.dart` |
| SMS/email OTP delivery | `auth_service.dart`, `otp_verify_screen.dart` |
| `flutter_secure_storage` for tokens | `auth_service.dart` |
| WebRTC / signaling | `call_screen.dart`, `waiting_room_screen.dart` |
| Google Maps API key | `maps_service.dart`, platform configs |
| Appointments persistence (API) | `local_appointments_repository.dart` |
| Chat persistence | `local_chat_repository.dart` |
| Push notifications (FCM/APNs) | `notification_store.dart` |
| Cloud file storage for medical records | `local_records_repository.dart` |
| Social auth (Google/Apple) | `social_auth_section.dart` |
| Payments integration | `main_shell.dart` payments tab |
| Crash reporting (Sentry/Crashlytics) | `main.dart` |
| Terms/Privacy real URLs | `signup_screen.dart` |
| Profile photo upload API | `profile_screen.dart` |
| Schedule/slot API | `local_schedule_repository.dart` |
| Remove demo credentials from release | `dev_auth_credentials.dart` |

---

*Analyzer target: 0 errors. Run `dart analyze lib` after changes.*
