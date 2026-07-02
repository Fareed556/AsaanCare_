# AsaanCare Phase 7 — Security Review Report

**Date:** 1 July 2026  
**Scope:** `lib/`, `android/`, `ios/`, `web/`, `pubspec.yaml`, manifests, config  
**Method:** Static review of auth, storage, permissions, secrets, input validation, platform configs  
**App state:** Pre-production prototype — mock auth, local-only persistence, no backend API, no Firebase

---

## Executive Summary

| Metric | Assessment |
|--------|------------|
| **Overall security posture** | **Critical — not production-ready** |
| **Authentication** | Mock in-memory singleton only |
| **Authorization** | None — no route guards |
| **Data at rest** | Plaintext SharedPreferences (PHI included) |
| **Network security** | No app API yet; external HTTPS only |
| **Compliance readiness (HIPAA/GDPR)** | Not ready |

AsaanCare must be treated as a **UI/UX prototype only**. Do **not** ship to production or collect real patient data until Critical and High findings are resolved.

| Severity | Count |
|----------|-------|
| Critical | 7 |
| High | 8 |
| Medium | 8 |
| Low / Informational | 8 |

---

## Critical — Block Production

### C1 — Mock authentication; passwords in plaintext memory

**Files:** `lib/services/auth_service.dart`, `lib/screens/auth/login_screen.dart`, `lib/screens/auth/reset_password_screen.dart`

`AuthService` stores `registeredPassword` as plain `String`. Login compares plaintext. No hashing, secure token storage, refresh tokens, or server validation.

**Risk:** Complete auth bypass in real deployment; credentials recoverable from memory.

---

### C2 — No authorization or route protection

**Files:** `lib/routes/app_routes.dart`, `lib/main.dart`

All routes (`/home`, `/medical-records`, `/prescriptions`, `/checkout`, `/call`, etc.) reachable without authenticated session. `initialRoute` is `/onboarding` but nothing prevents direct navigation to protected screens.

**Risk:** Unauthenticated access to medical records, prescriptions, wallet, telehealth flows.

---

### C3 — PHI stored unencrypted in SharedPreferences (including full file bytes)

**Files:**

| Component | Storage key | Sensitivity |
|-----------|-------------|-------------|
| `local_records_repository.dart` | `medical_records_v1` | **PHI** — PDFs/images as base64 in JSON |
| `local_health_repository.dart` | 10+ `health_*` keys | **PHI** — vitals, reminders |
| `local_prescriptions_repository.dart` | `prescriptions_v1` | **PHI** |
| `user_profile_store.dart` | `active_user_profile` | PII — name, email, phone, DOB, gender |

No `flutter_secure_storage`, no Keychain/Keystore encryption, no encryption at rest.

**Platform notes:**
- **Android/iOS:** SharedPreferences readable on rooted/jailbroken devices and via backups
- **Web:** Maps to **localStorage** — any XSS or extension can read PHI

**Risk:** HIPAA/GDPR violation; PHI exposure on device compromise or shared computers.

---

### C4 — No per-user data isolation on shared devices

**Files:** All `local_*_repository.dart` files

Storage keys are global (`medical_records_v1`, `wallet_balance_v1`, etc.), not scoped by user ID. Logout only clears `active_user_profile`. Medical records, health vitals, prescriptions, wallet, and cart persist across users.

**Risk:** Cross-user PHI leakage on shared family/work devices.

---

### C5 — Demo credentials committed to source control

**File:** `lib/config/dev_auth_credentials.dart`

```dart
static const String testEmail = 'fareed@gmail.com';
static const String testPassword = 'ahmed@2';
```

Login path gated by `kDebugMode` in `auth_service.dart`, but strings compile into release web builds (`build/web/main.dart.js`).

**Also:** `user_profile_store.dart` seeds demo profile for `DevAuthCredentials.testEmail` **without** `kDebugMode` guard.

**Risk:** Credential exposure in git history and release artifacts.

---

### C6 — OTP has no delivery channel in release builds

**File:** `lib/services/auth_service.dart`

Debug uses fixed OTP `123456`. Release generates random OTP in memory only — **no SMS/email API**. Registration and password reset cannot complete in release without backend.

**Risk:** Broken auth in release; future brute-force risk on 6-digit codes without rate limiting/TTL.

---

### C7 — Android release builds signed with debug keys

**File:** `android/app/build.gradle.kts` (L28–33)

```kotlin
release { signingConfig = signingConfigs.getByName("debug") }
```

**Risk:** Play Store rejection; key compromise affects all debug-signed builds.

---

## High — Fix Before Beta / Real Data

### H1 — Logout does not clear sensitive session or local PHI

**Files:** `profile_screen.dart` (`_logout()` → `clearActiveProfile()` only), `auth_service.dart` (`clearRegistrationState()` never called)

In-memory auth state and all SharedPreferences PHI persist after logout.

---

### H2 — Payment method details stored locally without tokenization

**Files:** `local_wallet_repository.dart` (`wallet_payment_methods_v1`), `add_payment_method_screen.dart`

Card/mobile numbers stored as plaintext `label` strings. No PCI-DSS tokenization or payment gateway.

**Risk:** PCI scope violation; financial PII exposure on device.

---

### H3 — Account enumeration via forgot-password flow

**File:** `forgot_password_screen.dart`

Distinct errors: *"No verified account found..."* vs success path.

**Risk:** Attackers discover registered accounts.

---

### H4 — Patient PII sent to third-party avatar service

**Files:** `app_image_assets.dart`, `patient_profile.dart`, `dummy_prescriptions.dart`

Real patient/doctor names URL-encoded to `https://ui-avatars.com/api/?name=...` on every avatar load.

**Risk:** Third-party data processor without disclosed consent; name leakage to external CDN.

---

### H5 — Google Maps API key will be client-exposed (especially web)

**Files:** `AndroidManifest.xml` (`YOUR_KEY_HERE`), `google_maps_loader_web.dart`, `hospital_map_screen.dart`

When real key is added, embedded in manifest and web JS bundle. No server-side proxy or documented key restrictions.

**Risk:** API key abuse, quota theft, billing fraud.

---

### H6 — Medical record upload lacks robust validation

**File:** `medical_records_screen.dart`

Upload accepts `pdf`, `jpg`, `png`, `jpeg` by extension only. No file size cap, magic-byte/MIME verification, or malware scanning.

**Risk:** Storage exhaustion; malicious file handling when mobile preview/download is implemented.

---

### H7 — iOS missing privacy usage strings for media/file access

**File:** `ios/Runner/Info.plist`

Has `NSLocationWhenInUseUsageDescription` only. Missing `NSPhotoLibraryUsageDescription`, `NSCameraUsageDescription`, `NSMicrophoneUsageDescription` (needed for `file_picker`, future video calls).

**Risk:** App Store rejection; permission failures.

---

### H8 — Consultation/chat/call flows have no transport security

**Files:** `local_chat_repository.dart` (in-memory), `call_screen.dart` (placeholder), `waiting_room_screen.dart` (simulated join)

No end-to-end encryption, authenticated signaling, or telehealth consent recording.

---

## Medium — Address in Hardening Phase

### M1 — No HTTPS enforcement, certificate pinning, or API layer

**File:** `pubspec.yaml` — no `http`/`dio` yet. When NestJS backend is integrated, add TLS enforcement and consider pinning. No `network_security_config.xml` on Android.

---

### M2 — Android backup may export SharedPreferences

**File:** `AndroidManifest.xml` — no `android:allowBackup="false"` or `fullBackupContent` exclusions. Default backup may include PHI.

---

### M3 — `.gitignore` does not cover common secret files

No entries for `.env`, `.env.*`, `google-services.json`, `GoogleService-Info.plist`, `key.properties`, `*.jks`, `*.p12`. No `.env` files exist today; pattern missing for future configs.

---

### M4 — Signup consent UX incomplete

**File:** `signup_screen.dart` — “Terms of Service” and “Privacy Policy” styled text, **not tappable links**. Checkbox gates registration without actual policy review.

**Risk:** Invalid consent for healthcare data processing.

---

### M5 — Login input validation weaker than signup

**File:** `login_screen.dart` — only non-empty checks; no email format validation; phone login accepts any string.

---

### M6 — Debug-only consultation bypass

**File:** `join_call_button.dart` — long-press join in `kDebugMode` only. Verify tree-shaking in release builds.

---

### M7 — Debug logging of user selections

**File:** `find_doctors_screen.dart` — `debugPrint('FindDoctors: selected specialty = $specialty')`. Low risk now; prohibit PHI logging when backend ships.

---

### M8 — Application ID still default example namespace

**File:** `android/app/build.gradle.kts` — `com.example.asaancare`. Store policy / branding issue.

---

## Low / Informational

| ID | Area | Finding |
|----|------|---------|
| L1 | Firebase | Not configured — no `google-services.json` or SDK |
| L2 | SQL injection | N/A — no SQLite; JSON in SharedPreferences |
| L3 | XSS | Low native risk (Flutter widgets). **Web:** no CSP in `index.html` |
| L4 | CSRF | N/A — no cookie sessions or state-changing HTTP APIs |
| L5 | Web file preview | `web_file_helper_web.dart` opens blob URLs — same-origin, acceptable |
| L6 | External links | Google Maps directions via `https://` — correct |
| L7 | Unused dep | `open_file` in pubspec with no `lib/` usage — reduce attack surface |
| L8 | Build artifacts | `build/web/main.dart.js` contains demo strings — ensure `build/` never committed |

---

## Area-by-Area Matrix

| Area | Status | Notes |
|------|--------|-------|
| API keys / secrets | ⚠️ Placeholder | Maps = `YOUR_KEY_HERE`; demo creds in source |
| Firebase | ✅ Not used | No config files |
| Authentication | ❌ Mock only | In-memory singleton |
| Authorization | ❌ None | No route guards |
| Input validation | ⚠️ Partial | Signup good; login/upload weak |
| SQL injection | ✅ N/A | No SQL |
| XSS | ✅ Low (Flutter) | Add CSP for web |
| CSRF | ✅ N/A | No backend |
| Local storage | ❌ Plaintext | All repos use SharedPreferences |
| Secure storage | ❌ Not used | No `flutter_secure_storage` |
| Token handling | ❌ None | No JWT/session |
| HTTPS | ⚠️ External only | No app API yet |
| Permissions | ⚠️ Partial | Android media+location; iOS location only |
| Logging | ✅ Minimal | One `debugPrint` |
| Privacy / consent | ❌ Weak | Non-functional ToS/Privacy links |
| Medical data | ❌ Critical | Unencrypted PHI at rest |
| Dev credentials | ⚠️ In repo | `dev_auth_credentials.dart` |

---

## SharedPreferences Keys — Sensitive Data Map

| Key | Repository / service | Data |
|-----|----------------------|------|
| `active_user_profile` | `user_profile_store.dart` | PII |
| `medical_records_v1` | `local_records_repository.dart` | **PHI** (base64 files) |
| `prescriptions_v1` | `local_prescriptions_repository.dart` | **PHI** |
| `health_*` (10+ keys) | `local_health_repository.dart` | **PHI** |
| `wallet_payment_methods_v1` | `local_wallet_repository.dart` | Financial PII |
| `wallet_balance_v1`, `wallet_transactions_v1` | `local_wallet_repository.dart` | Financial |
| `pharmacy_cart_v1`, `pharmacy_orders_v1` | pharmacy repos | Health commerce |

---

## Platform-Specific Risks

### Flutter (all platforms)

- Singleton `AuthService` — auth lost on process kill but profile/PHI persists
- No `--dart-define` or env-based config for secrets
- Repository interfaces ready for backend but **no auth header** pattern prepared

### Web

- SharedPreferences → **localStorage** (XSS = full PHI access)
- Google Maps API key visible in DevTools Network tab
- Compiled JS contains string literals (demo creds, dummy PHI)
- No CSP, no Subresource Integrity on scripts
- PWA manifest has no privacy disclosures

### Android

- `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_EXTERNAL_STORAGE` — broad media access
- `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` — geolocator
- Release signed with debug key
- Default backup may export prefs

### iOS

- Location permission string present
- **Missing** photo/camera/microphone strings for file picker and telehealth
- No Maps API key in AppDelegate (placeholder docs only)

---

## Positive Security Observations

- OTP verification compares against `_pendingOtp` — rejects wrong codes
- Demo login restricted to `kDebugMode` in `auth_service.dart`
- Signup validates email regex and minimum password length; strength indicator present
- File picker restricts extensions for medical uploads
- No hardcoded production API keys or Firebase configs
- Geolocator checks permission before requesting location
- Social auth buttons are non-functional stubs — no accidental OAuth misconfiguration
- No `print()` of sensitive data in production paths

---

## Recommended Remediation Priority

1. **Replace mock auth** with backend + JWT/refresh tokens + `flutter_secure_storage`
2. **Add auth middleware** — route guards; redirect unauthenticated users from PHI screens
3. **Encrypt PHI at rest** — secure storage or encrypted DB; never store file bytes in SharedPreferences
4. **Scope storage by user ID** — prefix keys; wipe all user data on logout/account switch
5. **Remove/strip `dev_auth_credentials.dart`** from release via `--dart-define` or conditional imports
6. **Implement real OTP** with SMS/email provider, TTL, attempt limits, rate limiting
7. **Add iOS privacy strings**; set `android:allowBackup="false"` or exclude sensitive prefs
8. **Configure release signing** and proper application ID
9. **Restrict Google Maps API key** (HTTP referrer / package / bundle restrictions)
10. **Replace ui-avatars.com** with local/generated avatars for HIPAA alignment
11. **Add tappable privacy policy + consent** before collecting health data
12. **When backend ships:** HTTPS only, cert pinning, no sensitive logs, PCI tokenization for payments

---

## Verdict

**Do not ship AsaanCare to production or collect real patient data** until all Critical findings and most High findings are resolved. Current state is appropriate for UI prototyping and local QA only.

---

*End of Phase 7 report.*
