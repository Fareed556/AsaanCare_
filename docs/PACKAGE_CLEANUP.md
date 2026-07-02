# Sprint 1 — Package Cleanup Report

**Date:** 1 July 2026  
**Method:** Full-project grep for `package:<name>` imports + `test/` + generated plugin registrant cross-check

---

## Removed (High Confidence)

### `open_file: ^3.5.10`

| Field | Value |
|-------|-------|
| **Reason** | Declared in pubspec but never imported in application or test code |
| **References searched** | `grep -r "open_file\|OpenFile" lib/ test/ pubspec.yaml` |
| **Results in lib/** | 0 imports |
| **Results in test/** | 0 imports |
| **Only hits** | `pubspec.yaml`, `pubspec.lock`, `build/`, `.dart_tool/`, generated `GeneratedPluginRegistrant.*` |
| **Safe to remove** | **Yes** |
| **Expected size reduction** | ~50–150 KB web `main.dart.js` after tree-shake; fewer Android/iOS native plugins registered |

---

### `geocoding: ^3.0.0`

| Field | Value |
|-------|-------|
| **Reason** | Declared alongside `geolocator` but never used; location uses `geolocator` only |
| **References searched** | `grep -r "geocoding\|Geocoding\|placemarkFrom" lib/ test/` |
| **Results in lib/** | 0 imports |
| **Results in test/** | 0 imports |
| **Only hits** | `pubspec.yaml`, lockfile, generated plugin registrants |
| **Safe to remove** | **Yes** |
| **Expected size reduction** | ~30–100 KB compiled JS; removes `geocoding_android` / `geocoding_ios` native plugins |

---

## Kept (Not High Confidence for Removal)

### `path_provider: ^2.1.5`

| Field | Value |
|-------|-------|
| **Reason to keep** | Explicit TODO comments reserve for mobile medical-record download |
| **References searched** | `grep -r "path_provider" lib/ test/` |
| **Results** | Comments only in `medical_records_screen.dart`, `local_records_repository.dart` |
| **Safe to remove** | **No** — future configuration documented in source |
| **Note** | Also pulled transitively by `shared_preferences` on Linux/Windows even if removed from pubspec |

---

### `cupertino_icons: ^1.0.8`

| Field | Value |
|-------|-------|
| **Reason to keep (Sprint 1)** | Standard Flutter template dep; zero usage but low priority |
| **References searched** | `grep -r "cupertino_icons\|CupertinoIcons" lib/ test/` |
| **Results** | 0 in lib/test |
| **Safe to remove** | **Probably** — deferred to avoid manifest churn in Sprint 1 |
| **Expected size reduction if removed later** | ~250 KB web font bundle |

---

## Unchanged (Verified in Use)

| Package | lib/ imports | Verdict |
|---------|--------------|---------|
| `google_fonts` | ~50 files | Keep |
| `cached_network_image` | `app_network_image.dart`, `doctor_avatar.dart` | Keep |
| `country_picker` | `auth_text_field.dart`, `country_code_selector.dart` | Keep |
| `iconsax` | ~40 files | Keep |
| `geolocator` | `location_service.dart` | Keep |
| `file_picker` | `pharmacy_screen.dart`, `medical_records_screen.dart` | Keep |
| `google_maps_flutter` | `maps_service.dart`, `hospital_map_screen.dart` | Keep |
| `url_launcher` | `hospital_map_screen.dart` | Keep |
| `shared_preferences` | All local repositories, `main.dart`, `user_profile_store.dart` | Keep |
| `percent_indicator` | `health_dashboard_screen.dart` | Keep |

---

## Commands Run After Removal

```bash
flutter pub get
dart analyze lib
```

---

*End of Package Cleanup Report.*
