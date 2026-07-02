# AsaanCare Phase 8 — Dependency Review Report

**Date:** 1 July 2026  
**Scope:** `pubspec.yaml`, `pubspec.lock`, `lib/` import analysis  
**Method:** `flutter pub outdated`, grep for `package:` imports, transitive dependency review  
**SDK:** Dart `^3.12.0` | Flutter stable

---

## Executive Summary

| Metric | Assessment |
|--------|------------|
| **Direct dependencies** | 14 packages (+ Flutter SDK) |
| **Unused packages** | **3** — `open_file`, `geocoding`, `path_provider` |
| **Outdated (major)** | 4 direct — `file_picker`, `geocoding`, `geolocator`, `google_fonts`, `open_file` |
| **Heavy / startup impact** | `google_fonts`, `google_maps_flutter`, `geolocator`, `iconsax` |
| **Duplicate functionality** | Runtime fonts vs bundled fonts; unused geocoding alongside geolocator |
| **Recommended removals** | 3 packages immediately |
| **Recommended replacements** | `google_fonts` → bundled Poppins; `percent_indicator` → lightweight custom widget |

---

## Direct Dependency Inventory

| Package | Locked | Latest | Used in `lib/`? | Verdict |
|---------|--------|--------|-----------------|---------|
| `flutter` | SDK | — | Yes | Keep |
| `cupertino_icons` | 1.0.8 | current | No direct imports | **Optional remove** (Material-only app) |
| `google_fonts` | 6.3.3 | **8.1.0** | Yes (~50 files) | **Replace** with bundled fonts for prod |
| `cached_network_image` | 3.4.1 | current | Yes (2 widgets) | Keep (or simplify to `Image.network`) |
| `country_picker` | 2.0.28 | current | Yes (auth) | Keep |
| `iconsax` | 0.0.8 | current | Yes (~40 files) | Keep; consider icon subset |
| `geolocator` | 13.0.4 | **14.0.3** | Yes (`location_service.dart`) | Keep; upgrade when testing location |
| `geocoding` | 3.0.0 | **4.0.0** | **No imports** | **Remove** |
| `file_picker` | 8.3.7 | 11.0.2 / beta 12 | Yes (pharmacy, records) | Keep; upgrade later |
| `open_file` | 3.5.11 | **4.0.0** | **No imports** | **Remove** |
| `path_provider` | 2.1.5 | current | **Comments only** | **Remove** until mobile download ships |
| `google_maps_flutter` | 2.12.3 | current | Yes (hospital map) | Keep; lazy-load only (already deferred on web) |
| `url_launcher` | 6.3.2 | current | Yes (`hospital_map_screen.dart`) | Keep |
| `shared_preferences` | 2.5.3 | current | Yes (all local repos) | Keep until secure backend storage |
| `percent_indicator` | 4.2.5 | current | Yes (health dashboard only) | **Optional replace** with `CircularProgressIndicator` |

---

## Unused Packages (Remove Now)

### 1. `open_file: ^3.5.10`

- **Evidence:** Zero `import 'package:open_file/...'` in `lib/`
- **Transitive bloat:** Pulls `open_file_linux`, `open_file_web`, `open_file_windows`
- **Action:** Remove from `pubspec.yaml`; run `flutter pub get`

### 2. `geocoding: ^3.0.0`

- **Evidence:** Zero usage in `lib/`; `location_service.dart` uses `geolocator` only
- **Transitive bloat:** `geocoding_android`, platform interfaces
- **Action:** Remove; add back when address reverse-geocoding is implemented

### 3. `path_provider: ^2.1.5`

- **Evidence:** Only referenced in TODO comments (`medical_records_screen.dart`, `local_records_repository.dart`)
- **Action:** Remove until mobile file save is implemented; document re-add in TODO

**Estimated impact:** Fewer native plugin registrants, slightly faster `flutter pub get`, smaller Android/iOS plugin surface, ~50–200 KB off compiled web JS after tree-shaking.

---

## Outdated Packages

From `flutter pub outdated` (1 July 2026):

| Package | Current | Resolvable | Latest | Recommendation |
|---------|---------|------------|--------|----------------|
| `file_picker` | 8.3.7 | 12.0.0-beta.7 | 11.0.2 | Stay on 8.x until mobile file flows tested; then upgrade to 11.x |
| `geocoding` | 3.0.0 | — | 4.0.0 | **Remove** (unused) |
| `geolocator` | 13.0.4 | 14.0.3 | 14.0.3 | Upgrade with permission regression test |
| `google_fonts` | 6.3.3 | 8.1.0 | 8.1.0 | **Do not upgrade** — replace with bundled fonts instead |
| `open_file` | 3.5.11 | — | 4.0.0 | **Remove** (unused) |

**Dev dependencies:** `flutter_lints` — up to date.

---

## Heavy Packages (Build Size & Startup)

| Package | Weight | Startup impact | Notes |
|---------|--------|----------------|-------|
| **`google_maps_flutter`** | Very high (native SDK + web JS) | High on map screen | Already deferred on web via `google_maps_loader.dart` |
| **`google_fonts`** | Medium dependency; **high runtime cost** | **High** — downloads Poppins from Google CDN on first paint (web) | 150+ runtime calls; causes FOUT |
| **`geolocator`** | High (native permissions, GPS) | Medium at app start if location requested early | Only used on hospital map flow |
| **`iconsax`** | Font file **1.23 MB** in web build | Low–medium | Full icon font bundled |
| **`file_picker`** | Medium (platform channels) | Low until picker opened | Needed for records/pharmacy |
| **`cached_network_image`** | Medium (+ `flutter_cache_manager`) | Low | Used for avatar loading |

### Web build contributors from packages (`build/web/`)

| Asset | Size | Source package |
|-------|------|----------------|
| `assets/packages/iconsax/.../iconsax.ttf` | 1.23 MB | `iconsax` |
| `assets/packages/cupertino_icons/.../CupertinoIcons.ttf` | 0.25 MB | `cupertino_icons` |
| `assets/fonts/MaterialIcons-Regular.otf` | 1.57 MB | Flutter Material |
| `main.dart.js` | 4.02 MB | All Dart code + deps |
| CanvasKit WASM variants | ~28 MB total | Flutter engine (not pub package) |

---

## Duplicate Functionality

| Overlap | Packages | Recommendation |
|---------|----------|----------------|
| Location + geocoding | `geolocator` + unused `geocoding` | Remove `geocoding` |
| Font loading | `google_fonts` + `app_text_styles.dart` | Bundle 2 Poppins weights in `assets/fonts/`; use `TextTheme` |
| Image loading | `cached_network_image` + simple avatars | Keep for now; ui-avatars URLs rarely need disk cache |
| Progress ring | `percent_indicator` + Flutter `CircularProgressIndicator` | Replace on health dashboard to drop 1 dependency |
| Icons | `iconsax` + Material Icons + Cupertino Icons | Remove `cupertino_icons` if unused; subset Iconsax |
| Notifications | `NotificationStore` + dead `NotificationService` | Delete legacy service (not a pub dep, but dead code) |

---

## Packages to Remove

```yaml
# Remove from pubspec.yaml:
# open_file: ^3.5.10      # unused
# geocoding: ^3.0.0       # unused
# path_provider: ^2.1.5   # not implemented yet
# cupertino_icons: ^1.0.8 # optional — no Cupertino widgets used
```

---

## Packages to Replace

| Current | Replace with | Why |
|---------|--------------|-----|
| `google_fonts` | Bundled `assets/fonts/Poppins-*.ttf` + `ThemeData(fontFamily: 'Poppins')` | Eliminates CDN fetch, improves offline startup, HIPAA-friendly (no Google font requests) |
| `percent_indicator` | `CircularProgressIndicator` + custom painter | 1 file usage; drop dependency |
| `cached_network_image` (optional) | `Image.network` + `errorBuilder` for ui-avatars | Simpler stack if caching not needed |

---

## Packages Affecting Startup Time

| Rank | Package | Impact | Mitigation |
|------|---------|--------|------------|
| 1 | `google_fonts` | Network font fetch on web cold start | Bundle fonts locally |
| 2 | Flutter CanvasKit (engine) | Loads ~7 MB WASM before first frame | Use `--web-renderer html` for dev; or skwasm in Flutter 3.22+ |
| 3 | `google_maps_flutter` | Maps JS when hospital screen opens | ✅ Already lazy-loaded |
| 4 | `shared_preferences` | Async init in `main.dart` | ✅ Already awaited once at startup |
| 5 | `iconsax` font decode | Parses 1.2 MB TTF | Subset font or migrate hot-path icons to Material |

---

## Packages Increasing Build Size

| Package | Android/iOS | Web |
|---------|-------------|-----|
| `google_maps_flutter` | +Maps SDK (large APK) | Maps JS when loaded |
| `geolocator` | Native location libs | WASM stub |
| `file_picker` | Platform implementations | web implementation |
| `iconsax` | Font in APK | 1.23 MB in assets |
| `google_fonts` | Minimal JAR | Runtime CDN (not in bundle, but affects perf) |

---

## Recommended `pubspec.yaml` (Minimal Production Set)

```yaml
dependencies:
  flutter:
    sdk: flutter
  # cupertino_icons — remove if unused
  # google_fonts — replace with bundled fonts
  cached_network_image: ^3.4.1
  country_picker: ^2.0.27
  iconsax: ^0.0.8
  geolocator: ^13.0.2
  file_picker: ^8.1.7
  google_maps_flutter: ^2.12.3
  url_launcher: ^6.3.2
  shared_preferences: ^2.5.3
  # percent_indicator — optional remove
```

---

## Action Checklist

- [ ] Remove `open_file`, `geocoding`, `path_provider`
- [ ] Remove `cupertino_icons` after confirming no Cupertino widgets
- [ ] Bundle Poppins; remove `google_fonts`
- [ ] Delete dead `NotificationService` code (not pub, but related cleanup)
- [ ] Run `flutter pub get` + `dart analyze lib` + `flutter test`
- [ ] Measure `main.dart.js` before/after with `flutter build web --release`
- [ ] Upgrade `geolocator` / `file_picker` in a dedicated QA pass

---

## Related Reports

- [`PHASE_9_BUILD_SIZE_REPORT.md`](PHASE_9_BUILD_SIZE_REPORT.md) — why the repo is ~135 MB
- [`PHASE_7_SECURITY_REPORT.md`](PHASE_7_SECURITY_REPORT.md) — `google_fonts` CDN privacy note
- [`PHASE_10_FINAL_REPORT.md`](PHASE_10_FINAL_REPORT.md) — master roadmap

---

*End of Phase 8 report.*
