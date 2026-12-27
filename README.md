# Pocket Zoo (`com.appruloft.pokemon_data_app`)

Modern **Botanical Emerald Field Guide** rebuilt for **Flutter 3.50 / Dart 3 / Android 16 (API 36)** with **zero third-party native plugin dependencies** and **100% offline, family-friendly wildlife exploration**.

## Highlights (v3.0.0, versionCode `5001`)
- **36 curated wildlife species** across **7 classes:** Mammals, Birds, Reptiles, Amphibians, Marine Life, Insects, and Rare & Endemic
- **Zero fragile external scripts:** Replaced the legacy 2020 Google Apps Script endpoint with an instant offline dataset
- **Bespoke layered paper-cut biome artwork** (`CustomPainter`), adaptive launcher icon, and Play Store feature graphic in `store_assets/`
- **Interactive discovery:** Species of the Day spotlight, live search, category & IUCN conservation status filters, Field Profile meters, **Field Journal** (offline bookmarks), **Species Comparison** view, and **Field Ranger Quiz** with persistent high score
- **100% offline, zero ads, zero permissions:** No `INTERNET` permission, zero tracking, COPPA & Play Data Safety friendly
- **Future-proof Android build:** Gradle `9.5`, AGP `9.3`, Kotlin `2.4`, `compileSdk = 36`, `targetSdk = 36`, `minSdk = 24`, edge-to-edge UI, predictive back, R8 shrinking, 16 KB page-size compliant

## Build & Sign
```bash
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release
```
See [policy/privacy_policy.md](policy/privacy_policy.md) for the updated privacy policy and `store_assets/` for the 512×512 icon and 1024×500 feature graphic.
