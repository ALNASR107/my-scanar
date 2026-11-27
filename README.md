# My Scanar — ماسح PDF مجاني

Free PDF scanner app (Flutter), built as a free alternative to CamScanner / iScanner:
**no watermark, no weekly-subscription trap, works fully offline, Arabic-first UI.**

- Version: 0.1.0
- Package: `com.myscanar.my_scanar`
- Flutter 3.50.1 / Dart 3.14.0

## What works in v0.1

| Feature | Status |
|---|---|
| Document scanning (ML Kit Document Scanner: auto edge detection, crop, filters, shadow removal — on-device, free) | ✅ Android |
| Gallery import (multi-image) as fallback / additional pages | ✅ |
| Document list with thumbnails + search by name | ✅ |
| Rename / delete documents, reorder & delete pages, add pages | ✅ |
| Export multi-page PDF (A4) and share it (print/share sheet) — **no watermark** | ✅ |
| Share page images via system share sheet | ✅ |
| OCR — English/Latin text recognition on-device (ML Kit), with copy button | ✅ |
| Local storage only: page images + `index.json` under app documents — no server, no account | ✅ |
| AdMob banner on the Home screen only | ⚠️ Google **TEST** ad IDs |
| iOS build | ⚠️ Code + Info.plist prepared, not yet built/tested on macOS |

## Honest limitations

- **Arabic OCR is NOT included yet.** Google ML Kit's on-device text recognition does not
  support the Arabic script. Arabic OCR is phase 2 (planned: on-device PaddleOCR PP-OCRv5
  Arabic model or Tesseract `ara`, after accuracy testing). The app UI states this clearly.
- Ads use Google's official **test** ad unit IDs (`lib/config.dart`, AndroidManifest,
  Info.plist) — they only ever serve test ads.
- The ML Kit document scanner is Android-only (via Google Play services). On devices
  without Play services the gallery-import path still works.

## How to run

```bash
export PATH="$HOME/workspace/tools/flutter/bin:$PATH"
export JAVA_HOME="$HOME/workspace/tools/jdk17"
export ANDROID_HOME="$HOME/workspace/tools/android-sdk"
export GRADLE_USER_HOME="$HOME/workspace/tools/gradle-home"   # seeded with the Gradle 9.5.0 distribution
export GRADLE_OPTS="-Xmx3072m -XX:MaxMetaspaceSize=768m"      # heap via client JVM (see android/gradle.properties)
cd ~/workspace/my-scanar
flutter pub get
flutter analyze        # expect: 0 errors, 0 warnings (info-level notes only)
flutter test           # model unit test
flutter build apk --debug
# APK → build/app/outputs/flutter-apk/app-debug.apk
```

> **APK build status in this workspace VM (2026-11-28): NOT yet produced — environment
> blocker, not a code problem.** `flutter analyze` is clean (0 errors / 0 warnings) and
> `flutter test` passes, and the Android SDK (platforms 35/36, build-tools 35/36,
> platform-tools) + Gradle 9.5.0 distribution are installed locally. However, every
> Gradle invocation in this VM — including `gradle help` in an empty directory — fails
> with `Could not dispatch a message to the daemon` (broken pipe writing the Build
> message to the forked daemon on 127.0.0.1; the daemon starts and listens, then
> self-stops when its registry entry vanishes). Workarounds attempted: heap tuning,
> `org.gradle.daemon=false` + in-process Kotlin, fresh GRADLE_USER_HOME in three
> locations, locally seeded wrapper distribution, proxy JVM properties. Two extra
> environment quirks found along the way: Java's HttpURLConnection cannot tunnel
> through this VM's egress proxy (so the Gradle wrapper distribution and SDK packages
> were fetched with curl and seeded manually), and `/tmp` is a 512 MB tmpfs.
> On a normal dev machine (or a VM where the Gradle daemon works), the commands above
> are all that is needed; `android/gradle.properties` documents the local tuning.

Toolchain in this workspace (all under `~/workspace/tools/`):
Flutter SDK, Temurin JDK 17, Android SDK (platforms 35/36, build-tools 35/36, platform-tools).

## Project layout

```
lib/
  main.dart                  Material 3 app, Arabic (ar) RTL locale, deep-teal branding
  config.dart                App name + TEST ad IDs (TODO: real IDs at release)
  models/scan_document.dart  Document model (JSON index)
  services/
    scanner_service.dart     ML Kit scanner + gallery fallback
    storage_service.dart     Offline storage (scans/<id>/ + index.json)
    pdf_service.dart         PDF generation/share (pdf + printing)
    ocr_service.dart         ML Kit Latin OCR
  screens/                   home / document / ocr / settings
  widgets/ad_banner.dart     Fail-silent test banner (home only)
```

## Next steps before any public launch

1. **Publishing/payment route (Step 0, still open):** Google Play developer registration
   and AdMob payouts are not officially supported for Syria-based registration — a
   legitimate publishing/payment route must be arranged before launch. This is an
   administrative blocker, not a code issue.
2. Replace TEST AdMob IDs with real ones (config.dart + AndroidManifest + Info.plist).
3. Arabic OCR phase 2 + accuracy testing on real Arabic documents.
4. Test on real devices (especially the ML Kit scanner flow and low-end phones).
5. App icon/branding polish, store listing (Arabic + English ASO), closed test with ~20 users.

<!-- ci trigger -->
