# Sprint 1 — Safe Cleanup Report

**Date:** 1 July 2026  
**Scope:** Entire project (`lib/`, `test/`, `android/`, `ios/`, `web/`, `pubspec.yaml`, `assets/`)  
**Rule:** Only **High** confidence items were deleted or modified.

---

## High Confidence — Deleted

### 1. `lib/services/notification_service.dart`

| Field | Detail |
|-------|--------|
| **Why unused** | Superseded by `NotificationStore` + `NotificationModel`. Legacy singleton with duplicate dummy data. |
| **Verification** | `grep -r "NotificationService" lib/` → only this file + `notifications_sheet.dart`. No imports from active screens. |
| **Search results** | `home_screen.dart`, `notifications_screen.dart`, `notification_detail_screen.dart` all use `NotificationStore`. |
| **Confidence** | **High** |

### 2. `lib/models/app_notification.dart`

| Field | Detail |
|-------|--------|
| **Why unused** | Legacy model; active stack uses `lib/models/notification_model.dart`. |
| **Verification** | `grep -r "AppNotification" lib/` → only `notification_service.dart` + `notifications_sheet.dart`. |
| **Search results** | Zero references outside legacy notification trio. |
| **Confidence** | **High** |

### 3. `lib/widgets/notifications/notifications_sheet.dart`

| Field | Detail |
|-------|--------|
| **Why unused** | `showNotificationsSheet()` has zero call sites. Bottom sheet never invoked. |
| **Verification** | `grep -r "showNotificationsSheet\|notifications_sheet" lib/` → definition only. |
| **Search results** | Home/notifications use `Navigator` to `NotificationsScreen`, not this sheet. |
| **Confidence** | **High** |

---

## High Confidence — Package Removal (pubspec only)

See [`PACKAGE_CLEANUP.md`](PACKAGE_CLEANUP.md) for full detail.

| Package | Confidence | Action |
|---------|------------|--------|
| `open_file` | **High** | Removed — zero `import` in `lib/` or `test/` |
| `geocoding` | **High** | Removed — zero `import` in `lib/` or `test/` |

---

## Medium Confidence — Left Untouched

### `path_provider: ^2.1.5`

| Field | Detail |
|-------|--------|
| **Why it looks unused** | No `import 'package:path_provider/...'` in `lib/`. |
| **Verification** | Comments in `medical_records_screen.dart:174` and `local_records_repository.dart:80` explicitly reserve `path_provider` for upcoming mobile download. |
| **Search results** | TODO comments reference future implementation. |
| **Confidence** | **Medium** (future configuration) |
| **Action** | **Kept** per Sprint 1 rules |

### `cupertino_icons: ^1.0.8`

| Field | Detail |
|-------|--------|
| **Why it looks unused** | Zero `CupertinoIcons` / `Cupertino*` widget usage in `lib/` or `test/`. |
| **Verification** | Bundled in web build via Flutter asset manifest; standard template dependency. |
| **Uncertainty** | Removing changes bundled font manifest; low functional risk but not required for Sprint 1. |
| **Confidence** | **Medium** |
| **Action** | **Kept** — optional future removal |

### `assets/images/*.png` (doctor, logo, bg, esg)

| Field | Detail |
|-------|--------|
| **Why they look unused** | Zero string references to filenames in `lib/` or `test/`. |
| **Verification** | Declared via `pubspec.yaml` folder `assets/images/` → still bundled in web build. Generic `isAssetImage()` helper exists but no asset paths passed at runtime. |
| **Uncertainty** | May be used in future/onboarding/branding; deleting would shrink bundle but violates “compress only” image rule. |
| **Confidence** | **Medium** for delete / **High** for “safe to compress” |
| **Action** | **Kept**; lossless compression attempted (see CHANGELOG) |

---

## Low Confidence — Left Untouched

| Item | Reason |
|------|--------|
| Duplicate `avatarFor()` helpers in prescription/medicine dummy files | Active code paths; consolidation = refactor across modules |
| `lib/config/dev_auth_credentials.dart` | Used by `auth_service.dart` (auth module — do not modify) |
| `docs/*.md` audit reports | Documentation, not dead code |
| `build/`, `.dart_tool/` | Generated — removed via `flutter clean`, not source deletion |
| Root `flutter_01.png` (if present) | Not found in workspace at audit time |

---

## Build Cleanup (Generated Folders)

| Path | Type | Action |
|------|------|--------|
| `build/` | Generated | Removed via `flutter clean` |
| `.dart_tool/` | Generated | Removed via `flutter clean` |

No source folders deleted.

---

## Post-Cleanup Validation

```bash
flutter pub get
dart analyze lib
```

Expected: no errors (same 4 info-level web maps deprecation warnings as before).

---

*End of Safe Cleanup Report.*
