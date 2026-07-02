# AsaanCare Phase 9 — Build Size Audit Report

**Date:** 1 July 2026  
**Scope:** Full workspace disk usage, `build/`, `.dart_tool/`, `assets/`, web release artifacts  
**Method:** PowerShell directory measurement on `C:\Users\Fareed Ahmed\asaancare`  
**Question:** Why is the project approximately **135 MB**?

---

## Executive Summary

The **~135 MB figure is not your shipped app size**. It is almost entirely **local Flutter tooling cache** (`.dart_tool/`, **129 MB**) plus small source/assets (**~4 MB**). The full workspace with build artifacts is **~340 MB**.

| What users download | Typical size |
|---------------------|--------------|
| **Project folder (no `build/`)** | **~133–135 MB** ← matches your observation |
| **Project folder (with `build/`)** | **~340 MB** |
| **Web release (`build/web/`)** | **~48 MB** |
| **Actual app source (`lib/`)** | **0.77 MB** (154 files, ~22,866 lines) |

---

## Top-Level Folder Breakdown

| Folder / file | Size (MB) | % of ~135 MB (no build) | Shipped to users? |
|---------------|-----------|-------------------------|-------------------|
| **`.dart_tool/`** | **129.36** | **~96%** | **No** — dev cache (gitignored) |
| **`assets/`** | **2.87** | **~2%** | Yes |
| **`lib/`** | **0.77** | **~0.6%** | Yes (compiled) |
| **`android/`** | 0.22 | <1% | Yes (native shell) |
| **`ios/`**, **`web/`**, **`docs/`** | <0.2 each | <1% | Partial |
| **`build/`** (if present) | **206.12** | (separate) | No — generated |

### Why ~135 MB?

```
129.36 MB  .dart_tool/     ← flutter_build kernel cache (94 MB) + hooks (30 MB)
  2.87 MB  assets/
  0.77 MB  lib/
  ~2 MB    platform folders + misc
─────────
~135 MB    total without build/
```

**Conclusion:** Zip/upload the repo **without** `.dart_tool/` and `build/` → drops from ~135 MB to **~4–5 MB** of real project content.

---

## `.dart_tool/` Breakdown (129 MB)

| Subfolder | Size (MB) | Purpose |
|-----------|-----------|---------|
| `flutter_build/` | **94.32** | Incremental kernel snapshots, build graph |
| `hooks_runner/` | **30.56** | Dart 3.12+ build hooks |
| `chrome-device/` | 4.43 | DevTools / Chrome debug artifacts |
| Other | <0.1 | package config, version |

**Recommendation:** Never commit or upload `.dart_tool/`. Run `flutter clean` before archiving; teammates run `flutter pub get` to regenerate.

---

## `build/` Breakdown (206 MB — when present)

| Subfolder / file | Size (MB) | Purpose |
|------------------|-----------|---------|
| `*.cache.dill.track.dill` | **144.72** | Dart kernel snapshot (dev compile cache) |
| `test_cache/` | **76.06** | Widget test compilation cache |
| `web/` | **48.06** | Web release/debug output |
| `flutter_assets/` | 7.29 | Bundled assets from last run |
| `unit_test_assets/` | 6.06 | Test asset bundle |

**Recommendation:** Add `build/` to zip exclusions. CI should artifact only `build/web/` or APK/IPA outputs.

---

## Largest Assets (`assets/` — 2.87 MB)

| File | Size (MB) | Issue |
|------|-----------|-------|
| **`assets/images/doctor.png`** | **2.25** | **78% of all assets** — oversized for mobile/web |
| `assets/images/logo.png` | 0.43 | Acceptable; could WebP |
| `assets/images/bg.png` | 0.11 | OK |
| `assets/images/esg.png` | 0.08 | OK |

**Note:** `pubspec.yaml` declares `assets/images/` but onboarding no longer uses remote/bg images heavily — `doctor.png` may be legacy.

**Recommendations:**
1. Convert `doctor.png` → WebP @2x (~200–400 KB) — **save ~1.8 MB**
2. Run `pngquant` or `tinypng` on remaining PNGs
3. Remove unused images after auditing references

---

## Web Release — Largest Files (`build/web/` — 48 MB)

| File | Size (MB) | Category |
|------|-----------|----------|
| `canvaskit/canvaskit.wasm` | 6.89 | Flutter engine (CanvasKit) |
| `canvaskit/chromium/canvaskit.wasm` | 5.49 | Engine variant |
| `canvaskit/skwasm_heavy.wasm` | 4.93 | Engine variant |
| **`main.dart.js`** | **4.02** | **Compiled Dart app + packages** |
| `canvaskit/experimental_webparagraph/...` | 3.95 | Engine |
| `canvaskit/skwasm.wasm` | 3.42 | Engine |
| `canvaskit/wimp.wasm` | 3.35 | Engine |
| `assets/assets/images/doctor.png` | 2.25 | App asset (duplicated path) |
| `assets/fonts/MaterialIcons-Regular.otf` | 1.57 | Flutter Material icons (full set) |
| `assets/NOTICES` | 1.35 | License bundle |
| `assets/packages/iconsax/.../iconsax.ttf` | 1.23 | Iconsax font |
| `assets/packages/cupertino_icons/...` | 0.25 | Cupertino icons |

### JS chunks

Flutter web ships **`main.dart.js`** (single compiled bundle, ~4 MB) plus **`flutter_bootstrap.js`** and CanvasKit loader scripts. There is no code-splitting by route in default Flutter web builds.

---

## Largest Dart Libraries (in `main.dart.js`)

Contributors to the **4.02 MB** `main.dart.js` (estimated by dependency weight):

| Library | Approx. contribution | Notes |
|---------|---------------------|-------|
| Flutter framework | ~40–50% | Material, rendering, gestures |
| `google_fonts` | Medium | Font loader logic (runtime fetch) |
| `iconsax` | Medium | Icon data |
| App screens (41+) | Medium | Large god-files (`prescription_detail_screen.dart` ~989 lines) |
| `google_maps_flutter` web stubs | Low–medium | Full plugin even if map lazy-loaded |
| Repositories + dummy data | Low | JSON seed strings embedded |

**No videos** in project. **No custom font files** in assets (fonts loaded via `google_fonts` CDN + bundled Material/Iconsax).

---

## Fonts

| Font | Source | Size in web build |
|------|--------|-------------------|
| MaterialIcons-Regular.otf | Flutter SDK | 1.57 MB |
| iconsax.ttf | `iconsax` package | 1.23 MB |
| CupertinoIcons.ttf | `cupertino_icons` | 0.25 MB |
| Poppins | **Google Fonts CDN** (runtime) | Not in bundle; network at startup |

**Recommendation:** Bundle only Poppins Regular + SemiBold (~200 KB total); drop `google_fonts` CDN dependency.

---

## Cache & Generated Files to Exclude from Uploads

| Path | Size | Action |
|------|------|--------|
| `.dart_tool/` | 129 MB | **Never upload** |
| `build/` | 206 MB | **Never upload** (except release artifacts) |
| `*.dill`, `*.track.dill` | 145 MB | Generated by `flutter run` |
| `build/test_cache/` | 76 MB | Test cache |
| `.idea/` | small | IDE settings — optional exclude |

### Safe upload set (~4–5 MB)

```
lib/
assets/
android/ ios/ web/ macos/ linux/ windows/
pubspec.yaml pubspec.lock
analysis_options.yaml
docs/
test/
```

---

## Exact Recommendations

### Immediate (no code changes)

1. **`flutter clean`** before zipping — removes 206 MB `build/`
2. **Exclude `.dart_tool/` and `build/`** from ZIP — **135 MB → ~4 MB**
3. Document in README: `flutter pub get` after clone

### Asset optimization

4. **Compress `doctor.png`** (2.25 MB → ~300 KB WebP) — **−1.9 MB** web + mobile
5. Audit and delete unused images in `assets/images/`

### Dependency / bundle optimization

6. Remove unused packages (`open_file`, `geocoding`, `path_provider`) — **~3–8% smaller `main.dart.js`** (estimate)
7. Replace `google_fonts` with bundled Poppins — **200–800 ms faster web startup**
8. Remove `cupertino_icons` if unused — **−250 KB** web assets
9. Replace `percent_indicator` — minor JS savings
10. Lazy-import map screen as separate deferred module (advanced) — reduces initial JS parse

### Web-specific

11. For internal QA, test with `--web-renderer html` (smaller download, lower fidelity)
12. Production: consider CDN + gzip for `build/web/` (WASM compresses well)
13. Add `Content-Security-Policy` in `index.html` (security + cache policy)

### Mobile-specific

14. `google_maps_flutter` inflates APK significantly — use dynamic feature module or map-only flavor
15. Enable R8/ProGuard + split APKs by ABI for Play Store
16. Release signing with proper keystore (not debug key)

---

## Estimated Size Reductions

| Action | Project folder | Web release | Startup |
|--------|----------------|-------------|---------|
| Exclude `.dart_tool/` + `build/` from zip | **−330 MB** | — | — |
| Compress `doctor.png` | −1.9 MB | −1.9 MB | Faster decode |
| Remove 3 unused packages | −0 MB disk | −0.1–0.3 MB JS | Slightly faster |
| Bundle fonts, drop `google_fonts` | — | +0.2 MB assets | **−300–800 ms web** |
| Remove `cupertino_icons` | — | −0.25 MB | Minor |
| `flutter build web --release` vs debug | — | **−60%+ vs debug** | Much faster |

---

## Split Upload Advice (from your note)

When sharing the project, **do not upload one 135 MB+ ZIP**. Split work as:

| Part | Contents | Approx. size |
|------|----------|--------------|
| **Part 1 — Source** | `lib/`, `pubspec.yaml`, `assets/`, `test/` | ~4 MB |
| **Part 2 — Platform** | `android/`, `ios/`, `web/` | ~0.5 MB |
| **Part 3 — Docs** | `docs/` | ~0.1 MB |
| **Never upload** | `.dart_tool/`, `build/` | 335 MB wasted |

Recipients run:

```bash
flutter pub get
flutter run -d chrome
```

---

## Related Reports

- [`PHASE_8_DEPENDENCY_REPORT.md`](PHASE_8_DEPENDENCY_REPORT.md) — packages to remove
- [`PHASE_10_FINAL_REPORT.md`](PHASE_10_FINAL_REPORT.md) — master roadmap

---

*End of Phase 9 report.*
